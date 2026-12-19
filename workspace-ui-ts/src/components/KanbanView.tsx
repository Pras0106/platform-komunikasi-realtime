import React, { useEffect, useState } from "react";
import {
  AlertCircle,
  ArrowLeft,
  ArrowRight,
  KanbanSquare,
  Plus,
  Trash2,
} from "lucide-react";
import { railsApi } from "../services/api";
import type { Project, Task, TaskPriority, TaskStatus } from "../types";

interface KanbanViewProps {
  token: string;
  onGoToBilling: () => void;
}

const COLUMNS: { id: TaskStatus; label: string; accent: string }[] = [
  { id: "BACKLOG", label: "Backlog", accent: "border-slate-700" },
  { id: "TODO", label: "To Do", accent: "border-sky-500/40" },
  { id: "IN_PROGRESS", label: "In Progress", accent: "border-amber-500/40" },
  { id: "DONE", label: "Done", accent: "border-emerald-500/40" },
];

const PRIORITY_BADGE: Record<TaskPriority, string> = {
  HIGH: "bg-rose-500/15 text-rose-300 border-rose-500/30",
  MEDIUM: "bg-amber-500/15 text-amber-300 border-amber-500/30",
  LOW: "bg-slate-700/40 text-slate-300 border-slate-600/40",
};

export const KanbanView: React.FC<KanbanViewProps> = ({
  token,
  onGoToBilling,
}) => {
  const [projects, setProjects] = useState<Project[]>([]);
  const [activeProjectId, setActiveProjectId] = useState<string>("");
  const [tasks, setTasks] = useState<Task[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [draggedTaskId, setDraggedTaskId] = useState<string | null>(null);

  // New Task form
  const [showNewTask, setShowNewTask] = useState(false);
  const [newTitle, setNewTitle] = useState("");
  const [newPriority, setNewPriority] = useState<TaskPriority>("MEDIUM");

  // New Project form
  const [showNewProject, setShowNewProject] = useState(false);
  const [projectKey, setProjectKey] = useState("");
  const [projectName, setProjectName] = useState("");

  useEffect(() => {
    setLoading(true);
    railsApi
      .getProjects(token)
      .then(({ projects: fetched }) => {
        setProjects(fetched);
        if (fetched.length > 0) {
          setActiveProjectId((prev) => prev || fetched[0].id);
        }
      })
      .catch((err) => setError(err.message))
      .finally(() => setLoading(false));
  }, [token]);

  useEffect(() => {
    if (!activeProjectId) return;
    railsApi
      .getTasks(token, activeProjectId)
      .then(({ tasks: fetched }) => setTasks(fetched))
      .catch((err) => setError(err.message));
  }, [token, activeProjectId]);

  const handleMoveTask = async (task: Task, newStatus: TaskStatus) => {
    if (task.status === newStatus) return;

    // Optimistic update
    setTasks((prev) =>
      prev.map((t) => (t.id === task.id ? { ...t, status: newStatus } : t))
    );

    try {
      const { task: updated } = await railsApi.updateTask(token, task.id, {
        status: newStatus,
      });
      setTasks((prev) => prev.map((t) => (t.id === updated.id ? updated : t)));
    } catch (err) {
      setError(err instanceof Error ? err.message : "Gagal memindahkan tiket");
      // Revert
      setTasks((prev) =>
        prev.map((t) => (t.id === task.id ? { ...t, status: task.status } : t))
      );
    }
  };

  const handleCreateTask = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!newTitle.trim() || !activeProjectId) return;
    setError(null);

    try {
      const { task } = await railsApi.createTask(token, {
        project_id: activeProjectId,
        title: newTitle.trim(),
        priority: newPriority,
        status: "TODO",
      });
      setTasks((prev) => [...prev, task]);
      setNewTitle("");
      setShowNewTask(false);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Gagal membuat tiket");
    }
  };

  const handleDeleteTask = async (taskId: string) => {
    try {
      await railsApi.deleteTask(token, taskId);
      setTasks((prev) => prev.filter((t) => t.id !== taskId));
    } catch (err) {
      setError(err instanceof Error ? err.message : "Gagal menghapus tiket");
    }
  };

  const handleCreateProject = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!projectKey.trim() || !projectName.trim()) return;
    setError(null);

    try {
      const { project } = await railsApi.createProject(token, {
        key: projectKey.trim().toUpperCase(),
        name: projectName.trim(),
      });
      setProjects((prev) => [...prev, project]);
      setActiveProjectId(project.id);
      setProjectKey("");
      setProjectName("");
      setShowNewProject(false);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Gagal membuat project");
    }
  };

  return (
    <div className="flex-1 flex flex-col h-screen bg-slate-950 overflow-hidden">
      {/* Header */}
      <header className="h-14 px-6 border-b border-slate-800 flex items-center justify-between bg-slate-900/40 shrink-0">
        <div className="flex items-center gap-3">
          <KanbanSquare className="w-5 h-5 text-indigo-400" />
          <h1 className="font-semibold text-white">Kanban Board</h1>

          {projects.length > 0 && (
            <select
              value={activeProjectId}
              onChange={(e) => setActiveProjectId(e.target.value)}
              className="ml-2 bg-slate-900 border border-slate-700 rounded-lg px-2.5 py-1 text-xs text-slate-200 focus:outline-none focus:border-indigo-500"
            >
              {projects.map((p) => (
                <option key={p.id} value={p.id}>
                  [{p.key}] {p.name}
                </option>
              ))}
            </select>
          )}
        </div>

        <div className="flex items-center gap-2">
          <button
            onClick={() => setShowNewProject((v) => !v)}
            className="px-3 py-1.5 rounded-lg bg-slate-800 hover:bg-slate-700 text-xs font-medium text-slate-200 transition"
          >
            + Project
          </button>
          <button
            onClick={() => setShowNewTask((v) => !v)}
            className="px-3 py-1.5 rounded-lg bg-indigo-600 hover:bg-indigo-500 text-xs font-medium text-white flex items-center gap-1.5 transition"
          >
            <Plus className="w-3.5 h-3.5" />
            Tiket Baru
          </button>
        </div>
      </header>

      {/* Error / Quota Banner */}
      {error && (
        <div className="mx-6 mt-4 p-3 rounded-xl bg-rose-500/10 border border-rose-500/30 flex items-center justify-between text-xs text-rose-300">
          <div className="flex items-center gap-2">
            <AlertCircle className="w-4 h-4 shrink-0" />
            <span>{error}</span>
          </div>
          {error.toLowerCase().includes("kuota") && (
            <button
              onClick={onGoToBilling}
              className="px-2.5 py-1 rounded bg-rose-500/20 hover:bg-rose-500/30 font-semibold"
            >
              Upgrade Paket
            </button>
          )}
        </div>
      )}

      {/* Inline Forms */}
      {showNewProject && (
        <form
          onSubmit={handleCreateProject}
          className="mx-6 mt-4 p-4 rounded-xl bg-slate-900 border border-slate-800 flex flex-wrap items-center gap-3"
        >
          <input
            type="text"
            value={projectKey}
            onChange={(e) => setProjectKey(e.target.value)}
            placeholder="KEY (misal: OPS)"
            maxLength={6}
            className="w-36 px-3 py-1.5 rounded-lg bg-slate-950 border border-slate-700 text-xs text-white uppercase"
            required
          />
          <input
            type="text"
            value={projectName}
            onChange={(e) => setProjectName(e.target.value)}
            placeholder="Nama Project..."
            className="flex-1 min-w-[200px] px-3 py-1.5 rounded-lg bg-slate-950 border border-slate-700 text-xs text-white"
            required
          />
          <button
            type="submit"
            className="px-3.5 py-1.5 rounded-lg bg-indigo-600 hover:bg-indigo-500 text-xs font-medium text-white"
          >
            Simpan Project
          </button>
        </form>
      )}

      {showNewTask && (
        <form
          onSubmit={handleCreateTask}
          className="mx-6 mt-4 p-4 rounded-xl bg-slate-900 border border-slate-800 flex flex-wrap items-center gap-3"
        >
          <input
            type="text"
            value={newTitle}
            onChange={(e) => setNewTitle(e.target.value)}
            placeholder="Judul tiket..."
            className="flex-1 min-w-[220px] px-3 py-1.5 rounded-lg bg-slate-950 border border-slate-700 text-xs text-white"
            required
          />
          <select
            value={newPriority}
            onChange={(e) => setNewPriority(e.target.value as TaskPriority)}
            className="px-3 py-1.5 rounded-lg bg-slate-950 border border-slate-700 text-xs text-slate-200"
          >
            <option value="LOW">LOW</option>
            <option value="MEDIUM">MEDIUM</option>
            <option value="HIGH">HIGH</option>
          </select>
          <button
            type="submit"
            className="px-3.5 py-1.5 rounded-lg bg-indigo-600 hover:bg-indigo-500 text-xs font-medium text-white"
          >
            Buat Tiket
          </button>
        </form>
      )}

      {/* Kanban Columns */}
      <div className="flex-1 overflow-x-auto p-6">
        {loading ? (
          <div className="text-sm text-slate-500">Memuat papan Kanban...</div>
        ) : (
          <div className="grid grid-cols-4 gap-4 min-w-[920px] h-full">
            {COLUMNS.map((col, colIndex) => {
              const colTasks = tasks.filter((t) => t.status === col.id);
              return (
                <div
                  key={col.id}
                  onDragOver={(e) => e.preventDefault()}
                  onDrop={() => {
                    const dragged = tasks.find((t) => t.id === draggedTaskId);
                    if (dragged) handleMoveTask(dragged, col.id);
                    setDraggedTaskId(null);
                  }}
                  className={`flex flex-col bg-slate-900/50 border ${col.accent} rounded-xl p-3`}
                >
                  <div className="flex items-center justify-between mb-3 px-1">
                    <span className="text-xs font-bold uppercase tracking-wider text-slate-300">
                      {col.label}
                    </span>
                    <span className="text-[11px] px-2 py-0.5 rounded-full bg-slate-800 text-slate-400">
                      {colTasks.length}
                    </span>
                  </div>

                  <div className="flex-1 overflow-y-auto space-y-2.5">
                    {colTasks.map((task) => (
                      <div
                        key={task.id}
                        draggable
                        onDragStart={() => setDraggedTaskId(task.id)}
                        className="p-3 rounded-lg bg-slate-900 border border-slate-800 hover:border-slate-700 cursor-grab active:cursor-grabbing space-y-2 transition"
                      >
                        <div className="flex items-center justify-between">
                          <span className="text-[11px] font-mono font-semibold text-indigo-400">
                            {task.ticket_code}
                          </span>
                          <span
                            className={`text-[10px] font-semibold px-1.5 py-0.5 rounded border ${PRIORITY_BADGE[task.priority]}`}
                          >
                            {task.priority}
                          </span>
                        </div>

                        <p className="text-sm font-medium text-slate-100 leading-snug">
                          {task.title}
                        </p>

                        <div className="flex items-center justify-between pt-1 border-t border-slate-800/80">
                          <span className="text-[11px] text-slate-500 truncate">
                            {task.assignee_name || "Unassigned"}
                          </span>

                          <div className="flex items-center gap-1">
                            {colIndex > 0 && (
                              <button
                                onClick={() =>
                                  handleMoveTask(task, COLUMNS[colIndex - 1].id)
                                }
                                title={`Pindah ke ${COLUMNS[colIndex - 1].label}`}
                                className="p-1 rounded hover:bg-slate-800 text-slate-400 hover:text-white"
                              >
                                <ArrowLeft className="w-3.5 h-3.5" />
                              </button>
                            )}
                            {colIndex < COLUMNS.length - 1 && (
                              <button
                                onClick={() =>
                                  handleMoveTask(task, COLUMNS[colIndex + 1].id)
                                }
                                title={`Pindah ke ${COLUMNS[colIndex + 1].label}`}
                                className="p-1 rounded hover:bg-slate-800 text-slate-400 hover:text-white"
                              >
                                <ArrowRight className="w-3.5 h-3.5" />
                              </button>
                            )}
                            <button
                              onClick={() => handleDeleteTask(task.id)}
                              title="Hapus tiket"
                              className="p-1 rounded hover:bg-slate-800 text-slate-500 hover:text-rose-400"
                            >
                              <Trash2 className="w-3.5 h-3.5" />
                            </button>
                          </div>
                        </div>
                      </div>
                    ))}
                  </div>
                </div>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
};
