defmodule CollabChat.Repo.Migrations.CreateChatRooms do
  use Ecto.Migration

  def change do
    create table(:chat_rooms, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :workspace_id, :binary_id, null: false
      add :name, :string, null: false
      add :slug, :string, null: false
      add :room_type, :string, null: false, default: "CHANNEL"

      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:chat_rooms, [:slug])
    create index(:chat_rooms, [:workspace_id])
  end
end
