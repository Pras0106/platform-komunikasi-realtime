defmodule CollabChatWeb.RoomController do
  use CollabChatWeb, :controller

  alias CollabChat.Chat

  def index(conn, _params) do
    user = conn.assigns.current_user
    rooms = Chat.list_rooms(user.workspace_id) |> Enum.map(&Chat.serialize_room/1)
    json(conn, %{rooms: rooms})
  end

  def create(conn, params) do
    user = conn.assigns.current_user

    attrs = %{
      workspace_id: user.workspace_id,
      name: params["name"],
      slug: params["slug"] || slugify(params["name"] || ""),
      room_type: params["room_type"] || "CHANNEL"
    }

    case Chat.create_room(attrs) do
      {:ok, room} ->
        conn
        |> put_status(:created)
        |> json(%{room: Chat.serialize_room(room)})

      {:error, changeset} ->
        conn
        |> put_status(:unprocessable_entity)
        |> json(%{errors: format_errors(changeset)})
    end
  end

  def messages(conn, %{"id" => room_id}) do
    user = conn.assigns.current_user

    case Chat.get_room(room_id) do
      nil ->
        conn |> put_status(:not_found) |> json(%{error: "Room not found"})

      room ->
        if room.workspace_id == user.workspace_id do
          messages = Chat.list_messages(room.id, 50) |> Enum.map(&Chat.serialize_message/1)
          json(conn, %{messages: messages})
        else
          conn |> put_status(:forbidden) |> json(%{error: "Forbidden"})
        end
    end
  end

  defp slugify(name) do
    name
    |> String.downcase()
    |> String.replace(~r/[^a-z0-9]+/, "-")
    |> String.trim("-")
  end

  defp format_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, _opts} -> msg end)
  end
end
