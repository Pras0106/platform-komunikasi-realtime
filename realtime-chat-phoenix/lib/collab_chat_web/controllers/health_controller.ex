defmodule CollabChatWeb.HealthController do
  use CollabChatWeb, :controller

  def index(conn, _params) do
    json(conn, %{
      status: "ok",
      service: "realtime-chat-phoenix",
      otp_node: Node.self(),
      timestamp: DateTime.utc_now()
    })
  end
end
