defmodule CollabChat.Auth.JWTTest do
  use ExUnit.Case, async: true

  alias CollabChat.Auth.JWT

  defp sign_hs256(payload) do
    secret = Application.get_env(:collab_chat, :auth)[:shared_secret]
    header = Base.url_encode64(Jason.encode!(%{alg: "HS256", typ: "JWT"}), padding: false)
    body = Base.url_encode64(Jason.encode!(payload), padding: false)
    sig = :crypto.mac(:hmac, :sha256, secret, "#{header}.#{body}") |> Base.url_encode64(padding: false)
    "#{header}.#{body}.#{sig}"
  end

  test "verifies a valid HS256 token" do
    token =
      sign_hs256(%{
        "user_id" => "22222222-2222-2222-2222-222222222221",
        "workspace_id" => "11111111-1111-1111-1111-111111111111",
        "name" => "Budi Santoso",
        "role" => "OWNER",
        "exp" => System.system_time(:second) + 3600
      })

    assert {:ok, claims} = JWT.verify(token)
    assert claims["name"] == "Budi Santoso"
  end

  test "rejects expired token" do
    token =
      sign_hs256(%{
        "user_id" => "22222222-2222-2222-2222-222222222221",
        "workspace_id" => "11111111-1111-1111-1111-111111111111",
        "name" => "Budi Santoso",
        "exp" => System.system_time(:second) - 10
      })

    assert {:error, :token_expired} == JWT.verify(token)
  end

  test "rejects tampered signature" do
    assert {:error, _} = JWT.verify("eyJhbGciOiJIUzI1NiJ9.eyJ1c2VyX2lkIjoiMSJ9.bad_sig")
  end
end
