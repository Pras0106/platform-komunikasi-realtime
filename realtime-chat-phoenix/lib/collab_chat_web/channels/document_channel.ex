defmodule CollabChatWeb.DocumentChannel do
  use CollabChatWeb, :channel

  alias CollabChat.{Documents, DocumentServer}
  alias CollabChatWeb.Presence

  @impl true
  def join("doc:" <> doc_id, _payload, socket) do
    case Documents.get_document(doc_id) do
      nil ->
        {:error, %{reason: "document_not_found"}}

      doc ->
        if doc.workspace_id == socket.assigns.workspace_id do
          case DocumentServer.get_state(doc_id) do
            {:ok, doc_state} ->
              send(self(), :after_join)
              {:ok, %{document: doc_state}, assign(socket, :doc_id, doc_id)}

            {:error, reason} ->
              {:error, %{reason: inspect(reason)}}
          end
        else
          {:error, %{reason: "forbidden"}}
        end
    end
  end

  @impl true
  def handle_info(:after_join, socket) do
    {:ok, _} =
      Presence.track(socket, socket.assigns.user_id, %{
        user_id: socket.assigns.user_id,
        name: socket.assigns.user_name,
        cursor: nil,
        online_at: System.system_time(:second)
      })

    push(socket, "presence_state", Presence.list(socket))
    {:noreply, socket}
  end

  @impl true
  def handle_in("doc:update", payload, socket) when is_map(payload) do
    doc_id = socket.assigns.doc_id
    updated_by = socket.assigns.user_name

    case DocumentServer.update_doc(doc_id, payload, updated_by) do
      {:ok, snapshot} ->
        broadcast_from!(socket, "doc:updated", snapshot)
        {:reply, {:ok, %{version: snapshot.version}}, socket}

      {:error, reason} ->
        {:reply, {:error, %{reason: inspect(reason)}}, socket}
    end
  end

  def handle_in("doc:cursor", %{"cursor" => cursor}, socket) do
    Presence.update(socket, socket.assigns.user_id, fn meta ->
      Map.put(meta, :cursor, cursor)
    end)

    {:noreply, socket}
  end
end
