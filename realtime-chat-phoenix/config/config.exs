import Config

config :collab_chat,
  ecto_repos: [CollabChat.Repo],
  generators: [timestamp_type: :utc_datetime_usec, binary_id: true]

config :collab_chat, CollabChatWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Phoenix.Endpoint.Cowboy2Adapter,
  render_errors: [
    formats: [json: CollabChatWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: CollabChat.PubSub,
  live_view: [signing_salt: "collab_lv_salt_2026"]

config :collab_chat, :auth,
  shared_secret:
    System.get_env("SHARED_AUTH_SECRET") ||
      "dev_shared_auth_secret_change_me_in_production_32bytes_min",
  internal_secret:
    System.get_env("INTERNAL_API_SECRET") ||
      "dev_internal_webhook_secret"

config :logger, :console,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

config :phoenix, :json_library, Jason

import_config "#{config_env()}.exs"
