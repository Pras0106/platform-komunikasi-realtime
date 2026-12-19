defmodule CollabChat.Documents do
  @moduledoc """
  Context for collaborative rich-text documents.
  """
  import Ecto.Query, warn: false
  alias CollabChat.Repo
  alias CollabChat.Documents.Document

  def list_documents(workspace_id) do
    Document
    |> where([d], d.workspace_id == ^workspace_id)
    |> order_by([d], desc: d.updated_at)
    |> Repo.all()
  end

  def get_document(id), do: Repo.get(Document, id)

  def create_document(attrs) do
    %Document{}
    |> Document.changeset(attrs)
    |> Repo.insert()
  end

  def update_document(%Document{} = doc, attrs) do
    doc
    |> Document.changeset(attrs)
    |> Repo.update()
  end

  def serialize_document(%Document{} = d) do
    %{
      id: d.id,
      workspace_id: d.workspace_id,
      title: d.title,
      content_json: d.content_json,
      content_html: d.content_html,
      version: d.version,
      updated_by: d.updated_by,
      updated_at: d.updated_at
    }
  end
end
