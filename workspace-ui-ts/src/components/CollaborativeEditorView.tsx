import React, { useEffect, useRef, useState } from "react";
import { Channel, Presence, Socket } from "phoenix";
import {
  Bold,
  CheckSquare,
  Code,
  FileText,
  Heading1,
  Heading2,
  Italic,
  List,
  Plus,
  Users,
  Wifi,
} from "lucide-react";
import { phoenixApi } from "../services/api";
import { extractPresenceList } from "../services/phoenixSocket";
import type { CollaborativeDocument, PresenceUser, User } from "../types";

interface CollaborativeEditorViewProps {
  token: string;
  socket: Socket | null;
  currentUser: User;
}

export const CollaborativeEditorView: React.FC<CollaborativeEditorViewProps> = ({
  token,
  socket,
  currentUser,
}) => {
  const [docs, setDocs] = useState<CollaborativeDocument[]>([]);
  const [activeDocId, setActiveDocId] = useState<string | null>(null);
  const [title, setTitle] = useState("");
  const [version, setVersion] = useState(1);
  const [updatedBy, setUpdatedBy] = useState("");
  const [collaborators, setCollaborators] = useState<PresenceUser[]>([]);
  const [joined, setJoined] = useState(false);

  const editorRef = useRef<HTMLDivElement | null>(null);
  const channelRef = useRef<Channel | null>(null);
  const debounceRef = useRef<number | null>(null);
  const localVersionRef = useRef<number>(1);

  useEffect(() => {
    phoenixApi
      .getDocuments(token)
      .then(({ documents }) => {
        setDocs(documents);
        if (documents.length > 0) {
          setActiveDocId((prev) => prev || documents[0].id);
        }
      })
      .catch((err) => console.error("Failed to fetch documents:", err));
  }, [token]);

  useEffect(() => {
    if (!socket || !activeDocId) return;

    setJoined(false);
    const channel = socket.channel(`doc:${activeDocId}`, {});
    channelRef.current = channel;

    const presence = new Presence(channel);
    presence.onSync(() => {
      setCollaborators(extractPresenceList(presence));
    });

    channel.on("doc:updated", (snapshot: CollaborativeDocument) => {
      if (snapshot.version > localVersionRef.current) {
        localVersionRef.current = snapshot.version;
        setVersion(snapshot.version);
        setTitle(snapshot.title);
        setUpdatedBy(snapshot.updated_by);

        if (
          editorRef.current &&
          editorRef.current.innerHTML !== snapshot.content_html
        ) {
          editorRef.current.innerHTML = snapshot.content_html;
        }
      }
    });

    channel
      .join()
      .receive("ok", (resp: { document: CollaborativeDocument }) => {
        setJoined(true);
        const doc = resp.document;
        localVersionRef.current = doc.version;
        setVersion(doc.version);
        setTitle(doc.title);
        setUpdatedBy(doc.updated_by);
        if (editorRef.current) {
          editorRef.current.innerHTML = doc.content_html || "<p></p>";
        }
      })
      .receive("error", () => {
        setJoined(false);
      });

    return () => {
      if (debounceRef.current) window.clearTimeout(debounceRef.current);
      channel.leave();
      channelRef.current = null;
    };
  }, [socket, activeDocId]);

  const pushDocUpdate = (nextTitle: string, nextHtml: string) => {
    if (!channelRef.current || !joined) return;
    if (debounceRef.current) window.clearTimeout(debounceRef.current);

    debounceRef.current = window.setTimeout(() => {
      channelRef.current
        ?.push("doc:update", {
          title: nextTitle,
          content_html: nextHtml,
          content_json: { type: "doc", html_length: nextHtml.length },
        })
        .receive("ok", (resp: { version: number }) => {
          localVersionRef.current = resp.version;
          setVersion(resp.version);
          setUpdatedBy(currentUser.name);
        });
    }, 250);
  };

  const handleEditorInput = () => {
    const html = editorRef.current?.innerHTML || "";
    pushDocUpdate(title, html);
    channelRef.current?.push("doc:cursor", {
      cursor: { section: "body", offset: html.length },
    });
  };

  const handleTitleChange = (nextTitle: string) => {
    setTitle(nextTitle);
    const html = editorRef.current?.innerHTML || "";
    pushDocUpdate(nextTitle, html);
  };

  const execFormat = (command: string, value?: string) => {
    editorRef.current?.focus();
    document.execCommand(command, false, value);
    handleEditorInput();
  };

  const insertChecklistItem = () => {
    editorRef.current?.focus();
    document.execCommand(
      "insertHTML",
      false,
      `<div><input type="checkbox" /> <span>Tugas baru...</span></div>`
    );
    handleEditorInput();
  };

  const handleCreateDoc = async () => {
    const newTitle = `Dokumen Baru ${docs.length + 1}`;
    try {
      const { document } = await phoenixApi.createDocument(token, newTitle);
      setDocs((prev) => [document, ...prev]);
      setActiveDocId(document.id);
    } catch (err) {
      console.error("Failed to create document:", err);
    }
  };

  return (
    <div className="flex-1 flex h-screen bg-slate-950 overflow-hidden">
      {/* Doc List Sub-Sidebar */}
      <div className="w-60 border-r border-slate-800 bg-slate-900/30 flex flex-col">
        <div className="h-14 px-4 border-b border-slate-800 flex items-center justify-between">
          <span className="text-xs font-semibold uppercase tracking-wider text-slate-400">
            Dokumen
          </span>
          <button
            onClick={handleCreateDoc}
            title="Buat dokumen baru"
            className="p-1.5 rounded-lg bg-indigo-600 hover:bg-indigo-500 text-white transition"
          >
            <Plus className="w-3.5 h-3.5" />
          </button>
        </div>

        <div className="flex-1 overflow-y-auto p-2 space-y-1">
          {docs.map((doc) => (
            <button
              key={doc.id}
              onClick={() => setActiveDocId(doc.id)}
              className={`w-full flex items-center gap-2 px-3 py-2 rounded-lg text-left text-xs transition ${
                activeDocId === doc.id
                  ? "bg-slate-800 text-white font-medium"
                  : "text-slate-400 hover:bg-slate-800/50 hover:text-slate-200"
              }`}
            >
              <FileText className="w-3.5 h-3.5 shrink-0 text-indigo-400" />
              <span className="truncate">{doc.title}</span>
            </button>
          ))}
        </div>
      </div>

      {/* Main Editor Area */}
      <div className="flex-1 flex flex-col h-screen overflow-hidden">
        {/* Top Bar */}
        <header className="h-14 px-6 border-b border-slate-800 flex items-center justify-between bg-slate-900/40 shrink-0">
          <div className="flex items-center gap-3">
            <span className="text-xs font-mono px-2 py-0.5 rounded bg-slate-800 text-slate-300">
              v{version}
            </span>
            <span className="text-xs text-slate-500">
              Terakhir diubah oleh <strong className="text-slate-300">{updatedBy || "-"}</strong>
            </span>
          </div>

          <div className="flex items-center gap-3">
            {/* Active Collaborators */}
            <div className="flex items-center gap-1.5 text-xs text-slate-300">
              <Users className="w-3.5 h-3.5 text-slate-400" />
              <div className="flex items-center gap-1">
                {collaborators.map((c) => (
                  <span
                    key={c.user_id}
                    className="px-2 py-0.5 rounded-full text-[11px] bg-indigo-500/20 text-indigo-300 border border-indigo-500/30"
                  >
                    {c.name.split(" ")[0]}
                  </span>
                ))}
              </div>
            </div>

            {joined && (
              <span className="flex items-center gap-1 text-[11px] text-emerald-400 bg-emerald-500/10 px-2.5 py-1 rounded-full border border-emerald-500/20">
                <Wifi className="w-3 h-3" />
                doc:* Synced
              </span>
            )}
          </div>
        </header>

        {/* Rich-Text Toolbar */}
        <div className="px-6 py-2 border-b border-slate-800 bg-slate-900/20 flex items-center gap-1 shrink-0">
          <button
            type="button"
            onClick={() => execFormat("bold")}
            title="Bold"
            className="p-1.5 rounded hover:bg-slate-800 text-slate-300"
          >
            <Bold className="w-4 h-4" />
          </button>
          <button
            type="button"
            onClick={() => execFormat("italic")}
            title="Italic"
            className="p-1.5 rounded hover:bg-slate-800 text-slate-300"
          >
            <Italic className="w-4 h-4" />
          </button>
          <button
            type="button"
            onClick={() => execFormat("formatBlock", "H1")}
            title="Heading 1"
            className="p-1.5 rounded hover:bg-slate-800 text-slate-300"
          >
            <Heading1 className="w-4 h-4" />
          </button>
          <button
            type="button"
            onClick={() => execFormat("formatBlock", "H2")}
            title="Heading 2"
            className="p-1.5 rounded hover:bg-slate-800 text-slate-300"
          >
            <Heading2 className="w-4 h-4" />
          </button>
          <button
            type="button"
            onClick={() => execFormat("insertUnorderedList")}
            title="Bullet List"
            className="p-1.5 rounded hover:bg-slate-800 text-slate-300"
          >
            <List className="w-4 h-4" />
          </button>
          <button
            type="button"
            onClick={() => execFormat("formatBlock", "PRE")}
            title="Code Block"
            className="p-1.5 rounded hover:bg-slate-800 text-slate-300"
          >
            <Code className="w-4 h-4" />
          </button>
          <button
            type="button"
            onClick={insertChecklistItem}
            title="Checklist"
            className="p-1.5 rounded hover:bg-slate-800 text-slate-300"
          >
            <CheckSquare className="w-4 h-4" />
          </button>
        </div>

        {/* Document Canvas */}
        <div className="flex-1 overflow-y-auto px-8 py-8">
          <div className="max-w-3xl mx-auto space-y-6">
            <input
              type="text"
              value={title}
              onChange={(e) => handleTitleChange(e.target.value)}
              placeholder="Judul Dokumen..."
              className="w-full bg-transparent text-3xl font-bold text-white placeholder-slate-600 focus:outline-none"
            />

            <div
              ref={editorRef}
              contentEditable={joined}
              onInput={handleEditorInput}
              suppressContentEditableWarning
              className="min-h-[420px] prose prose-invert prose-slate max-w-none focus:outline-none text-slate-200 leading-relaxed [&_h1]:text-2xl [&_h1]:font-bold [&_h1]:mb-3 [&_h2]:text-xl [&_h2]:font-semibold [&_h2]:mb-2 [&_pre]:bg-slate-900 [&_pre]:p-3 [&_pre]:rounded-lg [&_pre]:border [&_pre]:border-slate-800 [&_code]:bg-slate-800 [&_code]:px-1.5 [&_code]:py-0.5 [&_code]:rounded [&_ul]:list-disc [&_ul]:pl-6"
            />
          </div>
        </div>
      </div>
    </div>
  );
};
