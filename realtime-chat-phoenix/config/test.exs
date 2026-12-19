import Config

config :collab_chat, CollabChat.Repo,
  username: System.get_env("POSTGRES_USER") || "postgres",
  password: System.get_env("POSTGRES_PASSWORD") || "postgres",
  hostname: System.get_env("POSTGRES_HOST") || "localhost",
  port: String.to_integer(System.get_env("POSTGRES_PORT") || "5432"),
  database: "collab_phoenix_test",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: 10

config :collab_chat, CollabChatWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "test_only_secret_key_base_collab_chat_phoenix_64_chars_long_123456789",
  server: false

config :logger, level: :warning
