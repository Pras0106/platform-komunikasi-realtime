defmodule CollabChatWeb.WorkspaceChannel do
  use CollabChatWeb, :channel

  alias CollabChatWeb.Presence

  @impl true
  def join("workspace:" <> workspace_id, _payload, socket) do
    if workspace_id == socket.assigns.workspace_id do
      send(self(), :after_join)
      {:ok, %{workspace_id: workspace_id}, socket}
    else
      {:error, %{reason: "forbidden"}}
    end
  end

  @impl true
  def handle_info(:after_join, socket) do
    {:ok, _} =
      Presence.track(socket, socket.assigns.user_id, %{
        user_id: socket.assigns.user_id,
        name: socket.assigns.user_name,
        role: socket.assigns.role,
        online_at: System.system_time(:second)
      })

    push(socket, "presence_state", Presence.list(socket))
    {:noreply, socket}
  end
end
