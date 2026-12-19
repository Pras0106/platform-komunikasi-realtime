defmodule CollabChatWeb.UserSocket do
  use Phoenix.Socket

  alias CollabChat.Auth.JWT

  channel "room:*", CollabChatWeb.RoomChannel
  channel "workspace:*", CollabChatWeb.WorkspaceChannel
  channel "doc:*", CollabChatWeb.DocumentChannel

  @impl true
  def connect(%{"token" => token}, socket, _connect_info) do
    case JWT.verify(token) do
      {:ok, claims} ->
        socket =
          socket
          |> assign(:user_id, claims["user_id"])
          |> assign(:workspace_id, claims["workspace_id"])
          |> assign(:user_name, claims["name"])
          |> assign(:role, claims["role"] || "MEMBER")

        {:ok, socket}

      {:error, _reason} ->
        :error
    end
  end

  def connect(_params, _socket, _connect_info), do: :error

  @impl true
  def id(socket), do: "user_socket:#{socket.assigns.user_id}"
end
