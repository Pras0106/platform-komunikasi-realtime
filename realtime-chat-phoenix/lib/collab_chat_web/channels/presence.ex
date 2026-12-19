defmodule CollabChatWeb.Presence do
  @moduledoc """
  Tracks online users, typing indicators, and active document cursors
  across distributed BEAM nodes via Phoenix.Presence.
  """
  use Phoenix.Presence,
    otp_app: :collab_chat,
    pubsub_server: CollabChat.PubSub
end
