defmodule CollabChat.Auth.JWT do
  @moduledoc """
  Verifies HS256 JWT tokens issued by the Rails API (`pm-billing-rails`)
  using the shared `SHARED_AUTH_SECRET` contract.

  Expected payload claims:
    - `user_id` (UUID string)
    - `workspace_id` (UUID string)
    - `name` (string)
    - `role` ("OWNER" | "MEMBER")
    - `exp` (optional unix timestamp)
  """

  @spec verify(String.t()) :: {:ok, map()} | {:error, atom()}
  def verify(token) when is_binary(token) do
    with [header_b64, payload_b64, sig_b64] <- String.split(token, "."),
         {:ok, header_json} <- Base.url_decode64(header_b64, padding: false),
         {:ok, %{"alg" => "HS256"}} <- Jason.decode(header_json),
         {:ok, sig} <- Base.url_decode64(sig_b64, padding: false),
         expected_sig = hmac_sha256("#{header_b64}.#{payload_b64}"),
         true <- Plug.Crypto.secure_compare(sig, expected_sig),
         {:ok, payload_json} <- Base.url_decode64(payload_b64, padding: false),
         {:ok, claims} <- Jason.decode(payload_json),
         :ok <- validate_exp(claims),
         :ok <- validate_required_claims(claims) do
      {:ok, claims}
    else
      {:error, reason} -> {:error, reason}
      false -> {:error, :invalid_signature}
      _ -> {:error, :invalid_token}
    end
  end

  def verify(_), do: {:error, :missing_token}

  defp hmac_sha256(signing_input) do
    secret =
      Application.get_env(:collab_chat, :auth)[:shared_secret] ||
        raise "SHARED_AUTH_SECRET is not configured"

    :crypto.mac(:hmac, :sha256, secret, signing_input)
  end

  defp validate_exp(%{"exp" => exp}) when is_integer(exp) do
    if System.system_time(:second) <= exp, do: :ok, else: {:error, :token_expired}
  end

  defp validate_exp(_), do: :ok

  defp validate_required_claims(%{"user_id" => uid, "workspace_id" => wid, "name" => name})
       when is_binary(uid) and is_binary(wid) and is_binary(name) do
    :ok
  end

  defp validate_required_claims(_), do: {:error, :missing_claims}
end
