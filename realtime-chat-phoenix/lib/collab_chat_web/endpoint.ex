defmodule CollabChatWeb.Endpoint do
  use Phoenix.Endpoint, otp_app: :collab_chat

  socket "/socket", CollabChatWeb.UserSocket,
    websocket: [
      check_origin: [
        "http://localhost:5173",
        "http://127.0.0.1:5173",
        "http://localhost:3000"
      ]
    ],
    longpoll: false

  plug Plug.RequestId
  plug Plug.Telemetry, event_prefix: [:phoenix, :endpoint]

  plug CORSPlug,
    origin: ["http://localhost:5173", "http://127.0.0.1:5173"],
    headers: ["Authorization", "Content-Type", "Accept", "Origin", "X-Requested-With"],
    methods: ["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"]

  plug Plug.Parsers,
    parsers: [:urlencoded, :multipart, :json],
    pass: ["*/*"],
    json_decoder: Phoenix.json_library()

  plug Plug.MethodOverride
  plug Plug.Head
  plug CollabChatWeb.Router
end
