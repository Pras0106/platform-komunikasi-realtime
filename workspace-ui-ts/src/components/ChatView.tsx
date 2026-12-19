import React, { useEffect, useRef, useState } from "react";
import { Channel, Presence, Socket } from "phoenix";
import { Bot, Hash, Send, Wifi, WifiOff } from "lucide-react";
import { extractPresenceList } from "../services/phoenixSocket";
import type { ChatMessage, ChatRoom, PresenceUser, User } from "../types";

interface ChatViewProps {
  socket: Socket | null;
  room: ChatRoom | null;
  currentUser: User;
  onRoomPresenceChange?: (users: PresenceUser[]) => void;
}

export const ChatView: React.FC<ChatViewProps> = ({
  socket,
  room,
  currentUser,
  onRoomPresenceChange,
}) => {
  const [messages, setMessages] = useState<ChatMessage[]>([]);
  const [roomPresence, setRoomPresence] = useState<PresenceUser[]>([]);
  const [input, setInput] = useState("");
  const [joined, setJoined] = useState(false);
  const [errorToast, setErrorToast] = useState<string | null>(null);

  const channelRef = useRef<Channel | null>(null);
  const typingTimeoutRef = useRef<number | null>(null);
  const messagesEndRef = useRef<HTMLDivElement | null>(null);

  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: "smooth" });
  }, [messages]);

  useEffect(() => {
    if (!socket || !room) return;

    setJoined(false);
    setMessages([]);

    const channel = socket.channel(`room:${room.id}`, {});
    channelRef.current = channel;

    const presence = new Presence(channel);
    presence.onSync(() => {
      const list = extractPresenceList(presence);
      setRoomPresence(list);
      onRoomPresenceChange?.(list);
    });

    channel.on("new_msg", (msg: ChatMessage) => {
      setMessages((prev) => {
        if (prev.some((m) => m.id === msg.id)) return prev;
        return [...prev, msg];
      });
    });

    channel
      .join()
      .receive("ok", (resp: { messages?: ChatMessage[] }) => {
        setJoined(true);
        if (Array.isArray(resp.messages)) {
          setMessages(resp.messages);
        }
      })
      .receive("error", () => {
        setJoined(false);
        setErrorToast("Gagal bergabung ke channel Phoenix.");
      });

    return () => {
      if (typingTimeoutRef.current) {
        window.clearTimeout(typingTimeoutRef.current);
      }
      channel.leave();
      channelRef.current = null;
    };
  }, [socket, room?.id]);

  const sendTyping = (isTyping: boolean) => {
    if (!channelRef.current || !joined) return;
    channelRef.current.push("typing", { typing: isTyping });
  };

  const handleInputChange = (value: string) => {
    setInput(value);
    sendTyping(value.trim().length > 0);

    if (typingTimeoutRef.current) {
      window.clearTimeout(typingTimeoutRef.current);
    }
    typingTimeoutRef.current = window.setTimeout(() => {
      sendTyping(false);
    }, 2000);
  };

  const handleSend = (e: React.FormEvent) => {
    e.preventDefault();
    const trimmed = input.trim();
    if (!trimmed || !channelRef.current || !joined) return;

    setInput("");
    sendTyping(false);

    channelRef.current
      .push("new_msg", { body: trimmed })
      .receive("error", (err: { message?: string; reason?: string }) => {
        setErrorToast(err.message || err.reason || "Gagal mengirim pesan");
        setTimeout(() => setErrorToast(null), 3500);
      });
  };

  if (!room) {
    return (
      <div className="flex-1 flex items-center justify-center text-slate-500 text-sm">
        Pilih channel di sidebar untuk mulai berkomunikasi.
      </div>
    );
  }

  const typingUsers = roomPresence.filter(
    (u) => u.typing && u.user_id !== currentUser.id
  );

  return (
    <div className="flex-1 flex flex-col h-screen bg-slate-950">
      {/* Header */}
      <header className="h-14 px-6 border-b border-slate-800 flex items-center justify-between bg-slate-900/40 shrink-0">
        <div className="flex items-center gap-2">
          <Hash className="w-5 h-5 text-slate-400" />
          <h1 className="font-semibold text-white">{room.name}</h1>
          <span className="text-xs text-slate-500 ml-2">
            {roomPresence.length} online
          </span>
        </div>

        <div className="flex items-center gap-2 text-xs">
          {joined ? (
            <span className="flex items-center gap-1.5 text-emerald-400 bg-emerald-500/10 px-2.5 py-1 rounded-full border border-emerald-500/20">
              <Wifi className="w-3.5 h-3.5" />
              Phoenix WS Connected
            </span>
          ) : (
            <span className="flex items-center gap-1.5 text-amber-400 bg-amber-500/10 px-2.5 py-1 rounded-full border border-amber-500/20">
              <WifiOff className="w-3.5 h-3.5" />
              Connecting...
            </span>
          )}
        </div>
      </header>

      {/* Messages */}
      <div className="flex-1 overflow-y-auto p-6 space-y-4">
        {messages.length === 0 ? (
          <div className="text-center py-12 text-slate-500 text-sm">
            Belum ada pesan di #{room.name}. Mulai percakapan sekarang!
          </div>
        ) : (
          messages.map((msg) => {
            if (msg.message_type === "SYSTEM_TICKET_EVENT") {
              return (
                <div
                  key={msg.id}
                  className="flex items-start gap-3 p-3.5 rounded-xl bg-indigo-950/40 border border-indigo-500/30"
                >
                  <div className="w-8 h-8 rounded-lg bg-indigo-600/30 flex items-center justify-center text-indigo-300 shrink-0">
                    <Bot className="w-4 h-4" />
                  </div>
                  <div className="min-w-0 flex-1">
                    <div className="flex items-center gap-2">
                      <span className="text-xs font-semibold text-indigo-300">
                        {msg.sender_name}
                      </span>
                      <span className="text-[10px] px-1.5 py-0.5 rounded bg-indigo-500/20 text-indigo-300 font-medium">
                        KANBAN EVENT
                      </span>
                      <span className="text-[11px] text-slate-500">
                        {new Date(msg.inserted_at).toLocaleTimeString("id-ID", {
                          hour: "2-digit",
                          minute: "2-digit",
                        })}
                      </span>
                    </div>
                    <p className="text-sm text-slate-200 mt-1">{msg.body}</p>
                  </div>
                </div>
              );
            }

            const isOwn = msg.sender_id === currentUser.id;
            return (
              <div key={msg.id} className="flex items-start gap-3 group">
                <div
                  className={`w-9 h-9 rounded-lg flex items-center justify-center text-xs font-bold shrink-0 ${
                    isOwn
                      ? "bg-indigo-600 text-white"
                      : "bg-slate-800 text-slate-200"
                  }`}
                >
                  {msg.sender_name
                    .split(" ")
                    .map((n) => n[0])
                    .join("")
                    .slice(0, 2)}
                </div>
                <div className="min-w-0 flex-1">
                  <div className="flex items-baseline gap-2">
                    <span className="text-sm font-semibold text-white">
                      {msg.sender_name}
                    </span>
                    <span className="text-[11px] text-slate-500">
                      {new Date(msg.inserted_at).toLocaleTimeString("id-ID", {
                        hour: "2-digit",
                        minute: "2-digit",
                      })}
                    </span>
                  </div>
                  <p className="text-sm text-slate-300 mt-0.5 whitespace-pre-wrap break-words">
                    {msg.body}
                  </p>
                </div>
              </div>
            );
          })
        )}
        <div ref={messagesEndRef} />
      </div>

      {/* Typing Indicator & Error Toast */}
      <div className="px-6 h-6 flex items-center justify-between text-xs shrink-0">
        {typingUsers.length > 0 ? (
          <span className="text-slate-400 italic">
            {typingUsers.map((u) => u.name).join(", ")} sedang mengetik...
          </span>
        ) : (
          <span />
        )}
        {errorToast && <span className="text-rose-400">{errorToast}</span>}
      </div>

      {/* Composer */}
      <form onSubmit={handleSend} className="p-4 pt-1 shrink-0">
        <div className="flex items-center gap-2 bg-slate-900 border border-slate-800 rounded-xl px-4 py-2.5 focus-within:border-indigo-500 transition">
          <input
            type="text"
            value={input}
            onChange={(e) => handleInputChange(e.target.value)}
            placeholder={`Kirim pesan ke #${room.name}...`}
            disabled={!joined}
            className="flex-1 bg-transparent text-sm text-slate-100 placeholder-slate-500 focus:outline-none"
          />
          <button
            type="submit"
            disabled={!joined || !input.trim()}
            className="p-2 rounded-lg bg-indigo-600 hover:bg-indigo-500 disabled:opacity-40 text-white transition"
          >
            <Send className="w-4 h-4" />
          </button>
        </div>
      </form>
    </div>
  );
};
