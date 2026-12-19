import React, { useState } from "react";
import {
  CreditCard,
  FileText,
  Hash,
  KanbanSquare,
  LogOut,
  MessageSquare,
  Plus,
  RefreshCw,
  Users,
} from "lucide-react";
import type { ChatRoom, NavTab, PresenceUser, User, Workspace } from "../types";

interface SidebarProps {
  workspace: Workspace;
  currentUser: User;
  activeTab: NavTab;
  onSelectTab: (tab: NavTab) => void;
  rooms: ChatRoom[];
  activeRoomId: string | null;
  onSelectRoom: (roomId: string) => void;
  onCreateRoom: (name: string) => Promise<void>;
  onlineUsers: PresenceUser[];
  onSwitchDemoUser: (email: string) => void;
  onLogout: () => void;
}

export const Sidebar: React.FC<SidebarProps> = ({
  workspace,
  currentUser,
  activeTab,
  onSelectTab,
  rooms,
  activeRoomId,
  onSelectRoom,
  onCreateRoom,
  onlineUsers,
  onSwitchDemoUser,
  onLogout,
}) => {
  const [creatingRoom, setCreatingRoom] = useState(false);
  const [newRoomName, setNewRoomName] = useState("");

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault();
    const trimmed = newRoomName.trim();
    if (!trimmed) return;
    await onCreateRoom(trimmed);
    setNewRoomName("");
    setCreatingRoom(false);
  };

  const otherDemoEmail =
    currentUser.email === "budi@acme.dev" ? "sari@acme.dev" : "budi@acme.dev";
  const otherDemoLabel =
    currentUser.email === "budi@acme.dev" ? "Sari (MEMBER)" : "Budi (OWNER)";

  return (
    <aside className="w-64 bg-slate-900 border-r border-slate-800 flex flex-col h-screen shrink-0">
      {/* Workspace Header */}
      <div className="p-4 border-b border-slate-800 flex items-center justify-between">
        <div>
          <h2 className="font-bold text-white text-sm tracking-tight flex items-center gap-2">
            {workspace.name}
          </h2>
          <span className="text-[11px] text-slate-400">/{workspace.slug}</span>
        </div>
        <span className="text-[10px] font-bold px-2 py-0.5 rounded bg-indigo-500/20 text-indigo-300 border border-indigo-500/30">
          {workspace.plan_tier}
        </span>
      </div>

      {/* Main Navigation */}
      <div className="p-2 space-y-1 border-b border-slate-800">
        <button
          onClick={() => onSelectTab("chat")}
          className={`w-full flex items-center gap-2.5 px-3 py-2 rounded-lg text-sm font-medium transition ${
            activeTab === "chat"
              ? "bg-indigo-600/20 text-indigo-300"
              : "text-slate-400 hover:bg-slate-800/70 hover:text-slate-200"
          }`}
        >
          <MessageSquare className="w-4 h-4" />
          <span>Team Chat</span>
        </button>

        <button
          onClick={() => onSelectTab("kanban")}
          className={`w-full flex items-center gap-2.5 px-3 py-2 rounded-lg text-sm font-medium transition ${
            activeTab === "kanban"
              ? "bg-indigo-600/20 text-indigo-300"
              : "text-slate-400 hover:bg-slate-800/70 hover:text-slate-200"
          }`}
        >
          <KanbanSquare className="w-4 h-4" />
          <span>Kanban Board</span>
        </button>

        <button
          onClick={() => onSelectTab("docs")}
          className={`w-full flex items-center gap-2.5 px-3 py-2 rounded-lg text-sm font-medium transition ${
            activeTab === "docs"
              ? "bg-indigo-600/20 text-indigo-300"
              : "text-slate-400 hover:bg-slate-800/70 hover:text-slate-200"
          }`}
        >
          <FileText className="w-4 h-4" />
          <span>Collaborative Docs</span>
        </button>

        <button
          onClick={() => onSelectTab("billing")}
          className={`w-full flex items-center gap-2.5 px-3 py-2 rounded-lg text-sm font-medium transition ${
            activeTab === "billing"
              ? "bg-indigo-600/20 text-indigo-300"
              : "text-slate-400 hover:bg-slate-800/70 hover:text-slate-200"
          }`}
        >
          <CreditCard className="w-4 h-4" />
          <span>Billing & Plan</span>
        </button>
      </div>

      {/* Scrollable Channels & Presence */}
      <div className="flex-1 overflow-y-auto p-3 space-y-6">
        {/* Channels */}
        <div>
          <div className="flex items-center justify-between px-1 mb-2">
            <span className="text-[11px] font-semibold uppercase tracking-wider text-slate-500">
              Channels
            </span>
            <button
              onClick={() => setCreatingRoom((v) => !v)}
              title="Buat channel baru"
              className="text-slate-400 hover:text-white p-0.5 rounded"
            >
              <Plus className="w-3.5 h-3.5" />
            </button>
          </div>

          {creatingRoom && (
            <form onSubmit={handleCreate} className="mb-2">
              <input
                type="text"
                value={newRoomName}
                onChange={(e) => setNewRoomName(e.target.value)}
                placeholder="nama-channel"
                autoFocus
                className="w-full px-2.5 py-1.5 rounded bg-slate-950 border border-slate-700 text-xs text-slate-100 focus:outline-none focus:border-indigo-500"
              />
            </form>
          )}

          <div className="space-y-0.5">
            {rooms.map((room) => {
              const isSelected = activeTab === "chat" && activeRoomId === room.id;
              return (
                <button
                  key={room.id}
                  onClick={() => {
                    onSelectTab("chat");
                    onSelectRoom(room.id);
                  }}
                  className={`w-full flex items-center gap-2 px-2.5 py-1.5 rounded-md text-sm transition ${
                    isSelected
                      ? "bg-slate-800 text-white font-medium"
                      : "text-slate-400 hover:bg-slate-800/50 hover:text-slate-200"
                  }`}
                >
                  <Hash className="w-3.5 h-3.5 text-slate-500 shrink-0" />
                  <span className="truncate">{room.name}</span>
                </button>
              );
            })}
          </div>
        </div>

        {/* Phoenix Presence Online Users */}
        <div>
          <div className="flex items-center gap-1.5 px-1 mb-2">
            <Users className="w-3.5 h-3.5 text-slate-500" />
            <span className="text-[11px] font-semibold uppercase tracking-wider text-slate-500">
              Online ({onlineUsers.length})
            </span>
          </div>

          <div className="space-y-1.5">
            {onlineUsers.length === 0 ? (
              <p className="text-xs text-slate-600 px-2">Menunggu Phoenix Presence...</p>
            ) : (
              onlineUsers.map((u) => (
                <div
                  key={u.user_id}
                  className="flex items-center justify-between px-2 py-1 rounded-md bg-slate-950/40"
                >
                  <div className="flex items-center gap-2 min-w-0">
                    <span className="w-2 h-2 rounded-full bg-emerald-400 shrink-0 shadow-[0_0_8px_rgba(52,211,153,0.7)]" />
                    <span className="text-xs text-slate-200 truncate">
                      {u.name}
                      {u.user_id === currentUser.id ? " (Anda)" : ""}
                    </span>
                  </div>
                  {u.typing && (
                    <span className="text-[10px] text-amber-400 animate-pulse shrink-0">
                      typing...
                    </span>
                  )}
                </div>
              ))
            )}
          </div>
        </div>
      </div>

      {/* User Footer */}
      <div className="p-3 border-t border-slate-800 bg-slate-900/90 space-y-2">
        <div className="flex items-center justify-between">
          <div className="min-w-0">
            <div className="text-xs font-semibold text-white truncate">
              {currentUser.name}
            </div>
            <div className="text-[10px] text-slate-400 truncate">
              {currentUser.role} · {currentUser.email}
            </div>
          </div>
          <button
            onClick={onLogout}
            title="Keluar"
            className="p-1.5 rounded-md text-slate-400 hover:text-rose-400 hover:bg-slate-800 transition"
          >
            <LogOut className="w-4 h-4" />
          </button>
        </div>

        <button
          onClick={() => onSwitchDemoUser(otherDemoEmail)}
          className="w-full py-1.5 px-2.5 rounded-md bg-slate-800 hover:bg-slate-700 text-[11px] text-slate-200 flex items-center justify-center gap-1.5 transition"
        >
          <RefreshCw className="w-3 h-3" />
          <span>Switch ke {otherDemoLabel}</span>
        </button>
      </div>
    </aside>
  );
};
