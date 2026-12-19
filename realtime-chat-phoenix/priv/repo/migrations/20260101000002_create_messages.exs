defmodule CollabChat.Repo.Migrations.CreateMessages do
  use Ecto.Migration

  def change do
    create table(:messages, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :room_id, references(:chat_rooms, type: :binary_id, on_delete: :delete_all), null: false
      add :sender_id, :binary_id, null: false
      add :sender_name, :text, null: false
      add :body, :text, null: false
      add :message_type, :string, null: false, default: "TEXT"

      timestamps(type: :utc_datetime_usec, updated_at: false)
    end

    create index(:messages, [:room_id, :inserted_at])
  end
end
