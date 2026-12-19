export type PlanTier = "FREE" | "PRO" | "ENTERPRISE";
export type UserRole = "OWNER" | "MEMBER";
export type NavTab = "chat" | "kanban" | "docs" | "billing";

export type TaskStatus = "BACKLOG" | "TODO" | "IN_PROGRESS" | "DONE";
export type TaskPriority = "LOW" | "MEDIUM" | "HIGH";

export interface User {
  id: string;
  workspace_id: string;
  name: string;
  email: string;
  role: UserRole;
}

export interface Workspace {
  id: string;
  name: string;
  slug: string;
  plan_tier: PlanTier;
}

export interface AuthSession {
  token: string;
  user: User;
  workspace: Workspace;
}

export interface ChatRoom {
  id: string;
  workspace_id: string;
  name: string;
  slug: string;
  room_type: "CHANNEL" | "DIRECT";
}

export interface ChatMessage {
  id: string;
  room_id: string;
  sender_id: string;
  sender_name: string;
  body: string;
  message_type: "TEXT" | "SYSTEM_TICKET_EVENT";
  inserted_at: string;
}

export interface PresenceUser {
  user_id: string;
  name: string;
  role?: string;
  typing?: boolean;
  cursor?: { section?: string; offset?: number } | null;
  online_at: number;
}

export interface Project {
  id: string;
  workspace_id: string;
  key: string;
  name: string;
  description?: string | null;
  task_count: number;
  created_at: string;
}

export interface Task {
  id: string;
  project_id: string;
  project_key: string;
  assignee_id: string | null;
  assignee_name: string | null;
  ticket_code: string;
  title: string;
  description?: string | null;
  status: TaskStatus;
  priority: TaskPriority;
  position: number;
  updated_at: string;
}

export interface Subscription {
  id: string;
  plan_tier: PlanTier;
  status: "ACTIVE" | "PAST_DUE" | "CANCELED";
  monthly_price_cents: number;
  current_period_end: string;
}

export interface Invoice {
  id: string;
  invoice_number: string;
  amount_cents: number;
  status: "PAID" | "OPEN" | "VOID";
  issued_at: string;
}

export interface BillingInfo {
  plan_tier: PlanTier;
  limits: {
    max_projects: number | "Unlimited";
    max_members: number | "Unlimited";
    current_projects: number;
    current_members: number;
  };
  subscription: Subscription | null;
  invoices: Invoice[];
}

export interface CollaborativeDocument {
  id: string;
  workspace_id: string;
  title: string;
  content_json: Record<string, unknown>;
  content_html: string;
  version: number;
  updated_by: string;
  updated_at?: string;
}
