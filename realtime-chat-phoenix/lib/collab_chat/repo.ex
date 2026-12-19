defmodule CollabChat.Repo do
  use Ecto.Repo,
    otp_app: :collab_chat,
    adapter: Ecto.Adapters.Postgres
end
