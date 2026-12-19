defmodule CollabChat.Repo.Migrations.CreateDocuments do
  use Ecto.Migration

  def change do
    create table(:documents, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :workspace_id, :binary_id, null: false
      add :title, :text, null: false
      add :content_json, :map, null: false, default: %{}
      add :content_html, :text, null: false, default: ""
      add :version, :integer, null: false, default: 1
      add :updated_by, :text, null: false, default: "system"

      timestamps(type: :utc_datetime_usec)
    end

    create index(:documents, [:workspace_id])
  end
end
