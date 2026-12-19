WORKSPACE_ID = "11111111-1111-1111-1111-111111111111"
BUDI_ID = "22222222-2222-2222-2222-222222222221"
SARI_ID = "22222222-2222-2222-2222-222222222222"
PROJECT_ENG_ID = "55555555-5555-5555-5555-555555555551"

workspace = Workspace.find_or_create_by!(id: WORKSPACE_ID) do |w|
  w.name = "Acme Dev"
  w.slug = "acme-dev"
  w.plan_tier = "PRO"
end

budi = User.find_or_create_by!(id: BUDI_ID) do |u|
  u.workspace = workspace
  u.name = "Budi Santoso"
  u.email = "budi@acme.dev"
  u.password = "password123"
  u.role = "OWNER"
end

sari = User.find_or_create_by!(id: SARI_ID) do |u|
  u.workspace = workspace
  u.name = "Sari Wijaya"
  u.email = "sari@acme.dev"
  u.password = "password123"
  u.role = "MEMBER"
end

project = Project.find_or_create_by!(id: PROJECT_ENG_ID) do |p|
  p.workspace = workspace
  p.key = "ENG"
  p.name = "Core Platform Engineering"
  p.description = "Backend distributed chat, Kanban API, and collaborative workspace UI."
end

seed_tasks = [
  {
    ticket_code: "ENG-101",
    title: "Setup OTP Supervisor Tree & Phoenix Presence",
    description: "Ensure fault-tolerant WebSocket channels with Presence tracking.",
    status: "DONE",
    priority: "HIGH",
    position: 0,
    assignee: sari
  },
  {
    ticket_code: "ENG-102",
    title: "Implement Shared HS256 JWT Auth Contract",
    description: "Rails issues JWT on login; Phoenix verifies on socket connect/3.",
    status: "IN_PROGRESS",
    priority: "HIGH",
    position: 0,
    assignee: budi
  },
  {
    ticket_code: "ENG-103",
    title: "Kanban-to-Chat Real-Time Webhook Bridge",
    description: "Broadcast ticket status transitions to #general automatically.",
    status: "IN_PROGRESS",
    priority: "MEDIUM",
    position: 1,
    assignee: budi
  },
  {
    ticket_code: "ENG-104",
    title: "Collaborative Rich-Text Editor Sync (doc:*)",
    description: "Sync document edits & live cursors via DocumentServer GenServer.",
    status: "TODO",
    priority: "HIGH",
    position: 0,
    assignee: sari
  },
  {
    ticket_code: "ENG-105",
    title: "Subscription Quota Enforcement & Invoice History",
    description: "Limit project/member creation based on FREE, PRO, and ENTERPRISE tiers.",
    status: "BACKLOG",
    priority: "LOW",
    position: 0,
    assignee: nil
  }
]

seed_tasks.each do |attrs|
  Task.find_or_create_by!(ticket_code: attrs[:ticket_code]) do |t|
    t.project = project
    t.title = attrs[:title]
    t.description = attrs[:description]
    t.status = attrs[:status]
    t.priority = attrs[:priority]
    t.position = attrs[:position]
    t.assignee = attrs[:assignee]
  end
end

Subscription.find_or_create_by!(workspace: workspace) do |s|
  s.plan_tier = "PRO"
  s.status = "ACTIVE"
  s.monthly_price_cents = 4900
  s.current_period_end = 30.days.from_now
end

Invoice.find_or_create_by!(invoice_number: "INV-2026-001") do |inv|
  inv.workspace = workspace
  inv.amount_cents = 4900
  inv.status = "PAID"
  inv.issued_at = 30.days.ago
end

Invoice.find_or_create_by!(invoice_number: "INV-2026-002") do |inv|
  inv.workspace = workspace
  inv.amount_cents = 4900
  inv.status = "PAID"
  inv.issued_at = Time.current
end

puts "Seeded collab_rails_dev successfully."
