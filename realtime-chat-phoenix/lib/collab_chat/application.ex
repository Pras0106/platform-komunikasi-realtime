defmodule CollabChat.Application do
  @moduledoc """
  OTP Supervision Tree for CollabChat.

  Fault-tolerance strategy:
  - `:one_for_one` at the root so an isolated crash in the RateLimiter or a
    single DocumentServer never tears down PubSub, Presence, or active WebSocket
    connections.
  - `CollabChat.DocumentSupervisor` (`DynamicSupervisor`) isolates each active
    collaborative document into its own supervised `GenServer` process.
  """
  use Application

  @impl true
  def start(_type, _args) do
    children = [
      CollabChat.Repo,
      {Phoenix.PubSub, name: CollabChat.PubSub},
      CollabChatWeb.Presence,
      CollabChat.RateLimiter,
      {Registry, keys: :unique, name: CollabChat.DocumentRegistry},
      {DynamicSupervisor, name: CollabChat.DocumentSupervisor, strategy: :one_for_one},
      CollabChatWeb.Endpoint
    ]

    opts = [strategy: :one_for_one, name: CollabChat.Supervisor]
    Supervisor.start_link(children, opts)
  end

  @impl true
  def config_change(changed, _new, removed) do
    CollabChatWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
