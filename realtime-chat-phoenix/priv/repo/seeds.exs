alias CollabChat.Repo
alias CollabChat.Chat.{ChatRoom, Message}
alias CollabChat.Documents.Document

workspace_id = "11111111-1111-1111-1111-111111111111"
budi_id = "22222222-2222-2222-2222-222222222221"
sari_id = "22222222-2222-2222-2222-222222222222"

general_room_id = "33333333-3333-3333-3333-333333333331"
eng_room_id = "33333333-3333-3333-3333-333333333332"
spec_doc_id = "44444444-4444-4444-4444-444444444441"

unless Repo.get(ChatRoom, general_room_id) do
  Repo.insert!(%ChatRoom{
    id: general_room_id,
    workspace_id: workspace_id,
    name: "general",
    slug: "general",
    room_type: "CHANNEL"
  })
end

unless Repo.get(ChatRoom, eng_room_id) do
  Repo.insert!(%ChatRoom{
    id: eng_room_id,
    workspace_id: workspace_id,
    name: "engineering",
    slug: "engineering",
    room_type: "CHANNEL"
  })
end

if Repo.aggregate(Message, :count) == 0 do
  Repo.insert!(%Message{
    room_id: general_room_id,
    sender_id: budi_id,
    sender_name: "Budi Santoso",
    body: "Selamat datang di workspace Acme Dev! Semua update Kanban akan otomatis masuk ke sini.",
    message_type: "TEXT"
  })

  Repo.insert!(%Message{
    room_id: eng_room_id,
    sender_id: sari_id,
    sender_name: "Sari Wijaya",
    body: "Phoenix Presence & OTP DocumentServer sudah siap untuk kolaborasi real-time.",
    message_type: "TEXT"
  })
end

unless Repo.get(Document, spec_doc_id) do
  initial_html = """
  <h1>Spesifikasi Arsitektur Platform Kolaborasi</h1>
  <p>Dokumen ini disinkronkan secara <strong>real-time</strong> melalui Phoenix Channel <code>doc:*</code> dan dikelola oleh OTP <code>DocumentServer</code>.</p>
  <ul>
    <li><input type="checkbox" checked /> Setup PostgreSQL 16 (dual database)</li>
    <li><input type="checkbox" checked /> Phoenix Presence &amp; RateLimiter GenServer</li>
    <li><input type="checkbox" /> Integrasi Kanban Rails &amp; Editor Kolaboratif</li>
  </ul>
  """

  Repo.insert!(%Document{
    id: spec_doc_id,
    workspace_id: workspace_id,
    title: "Platform Architecture Spec",
    content_html: String.trim(initial_html),
    content_json: %{
      "type" => "doc",
      "content" => [
        %{
          "type" => "heading",
          "attrs" => %{"level" => 1},
          "content" => [%{"type" => "text", "text" => "Spesifikasi Arsitektur Platform Kolaborasi"}]
        },
        %{
          "type" => "paragraph",
          "content" => [
            %{"type" => "text", "text" => "Dokumen ini disinkronkan secara real-time melalui Phoenix Channel doc:*."}
          ]
        }
      ]
    },
    version: 1,
    updated_by: "Budi Santoso"
  })
end

IO.puts("Seeded collab_phoenix_dev successfully.")
