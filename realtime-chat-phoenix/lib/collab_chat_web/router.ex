defmodule CollabChatWeb.Router do
  use CollabChatWeb, :router

  pipeline :api do
    plug :accepts, ["json"]
  end

  pipeline :authenticated do
    plug :accepts, ["json"]
    plug CollabChatWeb.Plugs.AuthPlug
  end

  scope "/api", CollabChatWeb do
    pipe_through :api

    get "/health", HealthController, :index
    post "/internal/events", InternalEventController, :create
  end

  scope "/api", CollabChatWeb do
    pipe_through :authenticated

    get "/rooms", RoomController, :index
    post "/rooms", RoomController, :create
    get "/rooms/:id/messages", RoomController, :messages

    get "/documents", DocumentController, :index
    post "/documents", DocumentController, :create
    get "/documents/:id", DocumentController, :show
  end
end
