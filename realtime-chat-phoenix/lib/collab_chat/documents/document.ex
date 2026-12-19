defmodule CollabChat.Documents.Document do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "documents" do
    field :workspace_id, :binary_id
    field :title, :string
    field :content_json, :map, default: %{}
    field :content_html, :string, default: ""
    field :version, :integer, default: 1
    field :updated_by, :string, default: "system"

    timestamps(type: :utc_datetime_usec)
  end

  def changeset(document, attrs) do
    document
    |> cast(attrs, [:id, :workspace_id, :title, :content_json, :content_html, :version, :updated_by])
    |> validate_required([:workspace_id, :title, :version])
  end
end
