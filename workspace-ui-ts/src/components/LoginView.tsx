import React, { useState } from "react";
import { Layers, LogIn, ShieldCheck, Sparkles, UserCheck } from "lucide-react";
import { railsApi } from "../services/api";
import type { AuthSession } from "../types";

interface LoginViewProps {
  onSuccess: (session: AuthSession) => void;
}

const DEMO_USERS = [
  {
    name: "Budi Santoso",
    email: "budi@acme.dev",
    role: "OWNER",
    badge: "bg-indigo-500/20 text-indigo-300 border-indigo-500/40",
  },
  {
    name: "Sari Wijaya",
    email: "sari@acme.dev",
    role: "MEMBER",
    badge: "bg-emerald-500/20 text-emerald-300 border-emerald-500/40",
  },
];

export const LoginView: React.FC<LoginViewProps> = ({ onSuccess }) => {
  const [email, setEmail] = useState("budi@acme.dev");
  const [password, setPassword] = useState("password123");
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setLoading(true);
    try {
      const session = await railsApi.login(email, password);
      onSuccess(session);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Login gagal");
    } finally {
      setLoading(false);
    }
  };

  const handleDemoLogin = async (demoEmail: string) => {
    setError(null);
    setLoading(true);
    try {
      const session = await railsApi.demoLogin(demoEmail);
      onSuccess(session);
    } catch (err) {
      setError(
        err instanceof Error
          ? `${err.message} (Pastikan Rails API :3000 sudah berjalan)`
          : "Gagal login demo"
      );
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-slate-950 flex items-center justify-center p-4">
      <div className="w-full max-w-md bg-slate-900 border border-slate-800 rounded-2xl shadow-2xl p-8 space-y-6">
        <div className="flex items-center gap-3">
          <div className="w-11 h-11 rounded-xl bg-indigo-600 flex items-center justify-center shadow-lg shadow-indigo-600/30">
            <Layers className="w-6 h-6 text-white" />
          </div>
          <div>
            <h1 className="text-xl font-bold text-white tracking-tight">
              Acme Collab Platform
            </h1>
            <p className="text-xs text-slate-400">
              Elixir/Phoenix Chat + Rails Kanban + Collaborative Docs
            </p>
          </div>
        </div>

        {error && (
          <div className="p-3 rounded-lg bg-rose-500/10 border border-rose-500/30 text-rose-300 text-sm">
            {error}
          </div>
        )}

        <form onSubmit={handleSubmit} className="space-y-4">
          <div>
            <label className="block text-xs font-medium text-slate-300 mb-1.5">
              Email Workspace
            </label>
            <input
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              className="w-full px-3.5 py-2.5 rounded-lg bg-slate-950 border border-slate-800 text-slate-100 text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500"
              placeholder="nama@acme.dev"
              required
            />
          </div>

          <div>
            <label className="block text-xs font-medium text-slate-300 mb-1.5">
              Password
            </label>
            <input
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              className="w-full px-3.5 py-2.5 rounded-lg bg-slate-950 border border-slate-800 text-slate-100 text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500"
              placeholder="••••••••"
              required
            />
          </div>

          <button
            type="submit"
            disabled={loading}
            className="w-full py-2.5 px-4 rounded-lg bg-indigo-600 hover:bg-indigo-500 disabled:opacity-50 text-white font-medium text-sm flex items-center justify-center gap-2 transition"
          >
            <LogIn className="w-4 h-4" />
            {loading ? "Memverifikasi JWT..." : "Masuk ke Workspace"}
          </button>
        </form>

        <div className="pt-4 border-t border-slate-800 space-y-3">
          <div className="flex items-center gap-2 text-xs font-medium text-slate-400">
            <Sparkles className="w-3.5 h-3.5 text-amber-400" />
            <span>Demo User Switcher (Shared JWT)</span>
          </div>

          <div className="grid grid-cols-1 gap-2">
            {DEMO_USERS.map((u) => (
              <button
                key={u.email}
                type="button"
                disabled={loading}
                onClick={() => handleDemoLogin(u.email)}
                className="w-full p-3 rounded-xl bg-slate-950 hover:bg-slate-800/80 border border-slate-800 flex items-center justify-between transition text-left"
              >
                <div className="flex items-center gap-3">
                  <div className="w-8 h-8 rounded-full bg-slate-800 flex items-center justify-center text-slate-200 font-semibold text-xs">
                    {u.name
                      .split(" ")
                      .map((n) => n[0])
                      .join("")}
                  </div>
                  <div>
                    <div className="text-sm font-medium text-slate-100 flex items-center gap-1.5">
                      {u.name}
                      <UserCheck className="w-3.5 h-3.5 text-slate-500" />
                    </div>
                    <div className="text-xs text-slate-400">{u.email}</div>
                  </div>
                </div>
                <span
                  className={`text-[10px] font-semibold px-2 py-0.5 rounded-full border ${u.badge}`}
                >
                  {u.role}
                </span>
              </button>
            ))}
          </div>

          <p className="text-[11px] text-slate-500 flex items-center gap-1.5">
            <ShieldCheck className="w-3.5 h-3.5 text-emerald-500 shrink-0" />
            Token JWT dari Rails (:3000) langsung memvalidasi koneksi WebSocket Phoenix (:4000).
          </p>
        </div>
      </div>
    </div>
  );
};
