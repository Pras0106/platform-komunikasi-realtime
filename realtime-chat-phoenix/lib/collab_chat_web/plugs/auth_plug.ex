defmodule CollabChatWeb.Plugs.AuthPlug do
  @moduledoc """
  Extracts and verifies the `Authorization: Bearer <token>` JWT header
  using `CollabChat.Auth.JWT`.
  """
  import Plug.Conn
  import Phoenix.Controller, only: [json: 2]

  alias CollabChat.Auth.JWT

  def init(opts), do: opts

  def call(conn, _opts) do
    with ["Bearer " <> token] <- get_req_header(conn, "authorization"),
         {:ok, claims} <- JWT.verify(token) do
      conn
      |> assign(:current_user, %{
        id: claims["user_id"],
        workspace_id: claims["workspace_id"],
        name: claims["name"],
        role: claims["role"] || "MEMBER"
      })
    else
      _ ->
        conn
        |> put_status(:unauthorized)
        |> json(%{error: "Unauthorized"})
        |> halt()
    end
  end
end
