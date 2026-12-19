defmodule CollabChatWeb.DocumentController do
  use CollabChatWeb, :controller

  alias CollabChat.Documents

  def index(conn, _params) do
    user = conn.assigns.current_user
    docs = Documents.list_documents(user.workspace_id) |> Enum.map(&Documents.serialize_document/1)
    json(conn, %{documents: docs})
  end

  def show(conn, %{"id" => id}) do
    user = conn.assigns.current_user

    case Documents.get_document(id) do
      nil ->
        conn |> put_status(:not_found) |> json(%{error: "Document not found"})

      doc ->
        if doc.workspace_id == user.workspace_id do
          json(conn, %{document: Documents.serialize_document(doc)})
        else
          conn |> put_status(:forbidden) |> json(%{error: "Forbidden"})
        end
    end
  end

  def create(conn, params) do
    user = conn.assigns.current_user

    attrs = %{
      workspace_id: user.workspace_id,
      title: params["title"] || "Untitled Document",
      content_json: params["content_json"] || %{},
      content_html: params["content_html"] || "<p></p>",
      version: 1,
      updated_by: user.name
    }

    case Documents.create_document(attrs) do
      {:ok, doc} ->
        conn
        |> put_status(:created)
        |> json(%{document: Documents.serialize_document(doc)})

      {:error, changeset} ->
        errors = Ecto.Changeset.traverse_errors(changeset, fn {msg, _opts} -> msg end)
        conn |> put_status(:unprocessable_entity) |> json(%{errors: errors})
    end
  end
end
