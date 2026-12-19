defmodule CollabChatWeb.RoomChannel do
  use CollabChatWeb, :channel

  alias CollabChat.{Chat, RateLimiter}
  alias CollabChatWeb.Presence

  @impl true
  def join("room:" <> room_id, _payload, socket) do
    case Chat.get_room(room_id) do
      nil ->
        {:error, %{reason: "room_not_found"}}

      room ->
        if room.workspace_id == socket.assigns.workspace_id do
          send(self(), :after_join)
          messages = Chat.list_messages(room.id, 50) |> Enum.map(&Chat.serialize_message/1)
          {:ok, %{room: Chat.serialize_room(room), messages: messages}, assign(socket, :room_id, room.id)}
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
        role: socket.assigns.role,
        typing: false,
        online_at: System.system_time(:second)
      })

    push(socket, "presence_state", Presence.list(socket))
    {:noreply, socket}
  end

  @impl true
  def handle_in("new_msg", %{"body" => body}, socket) when is_binary(body) do
    trimmed = String.trim(body)

    if trimmed == "" do
      {:reply, {:error, %{reason: "empty_message"}}, socket}
    else
      user_id = socket.assigns.user_id
      room_id = socket.assigns.room_id

      case RateLimiter.check_rate(user_id, room_id) do
        :ok ->
          attrs = %{
            room_id: room_id,
            sender_id: user_id,
            sender_name: socket.assigns.user_name,
            body: trimmed,
            message_type: "TEXT"
          }

          case Chat.create_message(attrs) do
            {:ok, message} ->
              serialized = Chat.serialize_message(message)
              broadcast!(socket, "new_msg", serialized)

              Presence.update(socket, user_id, fn meta ->
                Map.put(meta, :typing, false)
              end)

              {:reply, {:ok, serialized}, socket}

            {:error, _changeset} ->
              {:reply, {:error, %{reason: "failed_to_save"}}, socket}
          end

        {:error, :rate_limited} ->
          {:reply, {:error, %{reason: "rate_limited", message: "Terlalu banyak pesan, coba lagi sebentar."}}, socket}
      end
    end
  end

  def handle_in("typing", %{"typing" => typing}, socket) when is_boolean(typing) do
    Presence.update(socket, socket.assigns.user_id, fn meta ->
      Map.put(meta, :typing, typing)
    end)

    {:noreply, socket}
  end
end
