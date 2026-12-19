defmodule CollabChatWeb.RoomChannelTest do
  use CollabChat.DataCase
  import Phoenix.ChannelTest

  alias CollabChat.Chat
  alias CollabChatWeb.{RoomChannel, UserSocket}

  @endpoint CollabChatWeb.Endpoint

  setup do
    workspace_id = Ecto.UUID.generate()
    user_id = Ecto.UUID.generate()

    {:ok, room} =
      Chat.create_room(%{
        workspace_id: workspace_id,
        name: "general",
        slug: "general-#{System.unique_integer([:positive])}",
        room_type: "CHANNEL"
      })

    {:ok, socket} =
      connect(UserSocket, %{
        "token" => build_token(user_id, workspace_id, "Budi Santoso")
      })

    {:ok, _, socket} = subscribe_and_join(socket, RoomChannel, "room:#{room.id}")
    %{socket: socket, room: room}
  end

  test "new_msg broadcasts to room subscribers", %{socket: socket} do
    ref = push(socket, "new_msg", %{"body" => "Halo tim!"})
    assert_reply ref, :ok, %{body: "Halo tim!", sender_name: "Budi Santoso"}
    assert_broadcast "new_msg", %{body: "Halo tim!", message_type: "TEXT"}
  end

  defp build_token(user_id, workspace_id, name) do
    secret = Application.get_env(:collab_chat, :auth)[:shared_secret]
    header = Base.url_encode64(Jason.encode!(%{alg: "HS256", typ: "JWT"}), padding: false)

    body =
      Base.url_encode64(
        Jason.encode!(%{
          "user_id" => user_id,
          "workspace_id" => workspace_id,
          "name" => name,
          "role" => "OWNER"
        }),
        padding: false
      )

    sig = :crypto.mac(:hmac, :sha256, secret, "#{header}.#{body}") |> Base.url_encode64(padding: false)
    "#{header}.#{body}.#{sig}"
  end
end
