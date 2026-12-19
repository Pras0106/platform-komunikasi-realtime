import type {
  AuthSession,
  BillingInfo,
  ChatMessage,
  ChatRoom,
  CollaborativeDocument,
  PlanTier,
  Project,
  Task,
  TaskPriority,
  TaskStatus,
} from "../types";

export const RAILS_API_URL =
  import.meta.env.VITE_RAILS_API_URL || "http://localhost:3000/api/v1";
export const PHOENIX_API_URL =
  import.meta.env.VITE_PHOENIX_API_URL || "http://localhost:4000/api";

async function request<T>(
  url: string,
  options: RequestInit = {},
  token?: string
): Promise<T> {
  const headers: Record<string, string> = {
    "Content-Type": "application/json",
    ...(options.headers as Record<string, string>),
  };

  if (token) {
    headers["Authorization"] = `Bearer ${token}`;
  }

  const res = await fetch(url, { ...options, headers });
  if (res.status === 204) {
    return undefined as T;
  }

  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    const message =
      data.error ||
      (Array.isArray(data.errors) ? data.errors.join(", ") : null) ||
      `HTTP ${res.status}`;
    throw new Error(message);
  }

  return data as T;
}

export const railsApi = {
  login(email: string, password: string): Promise<AuthSession> {
    return request<AuthSession>(`${RAILS_API_URL}/auth/login`, {
      method: "POST",
      body: JSON.stringify({ email, password }),
    });
  },

  demoLogin(email: string): Promise<AuthSession> {
    return request<AuthSession>(`${RAILS_API_URL}/auth/demo`, {
      method: "POST",
      body: JSON.stringify({ email }),
    });
  },

  me(token: string) {
    return request<{ user: AuthSession["user"]; workspace: AuthSession["workspace"] }>(
      `${RAILS_API_URL}/auth/me`,
      {},
      token
    );
  },

  getProjects(token: string) {
    return request<{ projects: Project[] }>(`${RAILS_API_URL}/projects`, {}, token);
  },

  createProject(token: string, payload: { key: string; name: string; description?: string }) {
    return request<{ project: Project }>(
      `${RAILS_API_URL}/projects`,
      { method: "POST", body: JSON.stringify(payload) },
      token
    );
  },

  getTasks(token: string, projectId?: string) {
    const qs = projectId ? `?project_id=${encodeURIComponent(projectId)}` : "";
    return request<{ tasks: Task[] }>(`${RAILS_API_URL}/tasks${qs}`, {}, token);
  },

  createTask(
    token: string,
    payload: {
      project_id: string;
      title: string;
      description?: string;
      status?: TaskStatus;
      priority?: TaskPriority;
    }
  ) {
    return request<{ task: Task }>(
      `${RAILS_API_URL}/tasks`,
      { method: "POST", body: JSON.stringify(payload) },
      token
    );
  },

  updateTask(
    token: string,
    taskId: string,
    payload: Partial<Pick<Task, "title" | "description" | "status" | "priority" | "position">>
  ) {
    return request<{ task: Task }>(
      `${RAILS_API_URL}/tasks/${taskId}`,
      { method: "PATCH", body: JSON.stringify(payload) },
      token
    );
  },

  deleteTask(token: string, taskId: string) {
    return request<void>(`${RAILS_API_URL}/tasks/${taskId}`, { method: "DELETE" }, token);
  },

  getBilling(token: string) {
    return request<BillingInfo>(`${RAILS_API_URL}/billing`, {}, token);
  },

  updateSubscription(token: string, planTier: PlanTier) {
    return request<BillingInfo>(
      `${RAILS_API_URL}/billing/subscription`,
      { method: "PATCH", body: JSON.stringify({ plan_tier: planTier }) },
      token
    );
  },
};

export const phoenixApi = {
  getRooms(token: string) {
    return request<{ rooms: ChatRoom[] }>(`${PHOENIX_API_URL}/rooms`, {}, token);
  },

  createRoom(token: string, name: string) {
    return request<{ room: ChatRoom }>(
      `${PHOENIX_API_URL}/rooms`,
      {
        method: "POST",
        body: JSON.stringify({ name, room_type: "CHANNEL" }),
      },
      token
    );
  },

  getRoomMessages(token: string, roomId: string) {
    return request<{ messages: ChatMessage[] }>(
      `${PHOENIX_API_URL}/rooms/${roomId}/messages`,
      {},
      token
    );
  },

  getDocuments(token: string) {
    return request<{ documents: CollaborativeDocument[] }>(
      `${PHOENIX_API_URL}/documents`,
      {},
      token
    );
  },

  createDocument(token: string, title: string) {
    return request<{ document: CollaborativeDocument }>(
      `${PHOENIX_API_URL}/documents`,
      {
        method: "POST",
        body: JSON.stringify({
          title,
          content_html: `<h1>${title}</h1><p>Mulai menulis kolaborasi di sini...</p>`,
          content_json: { type: "doc", content: [] },
        }),
      },
      token
    );
  },
};
