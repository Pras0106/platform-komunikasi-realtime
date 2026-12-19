class JwtService
  ALGORITHM = "HS256"
  DEFAULT_EXPIRY = 7.days

  def self.secret
    ENV.fetch("SHARED_AUTH_SECRET", "dev_shared_auth_secret_change_me_in_production_32bytes_min")
  end

  def self.encode(user)
    payload = {
      user_id: user.id,
      workspace_id: user.workspace_id,
      name: user.name,
      role: user.role,
      exp: (Time.current + DEFAULT_EXPIRY).to_i
    }

    JWT.encode(payload, secret, ALGORITHM)
  end

  def self.decode(token)
    decoded, = JWT.decode(token, secret, true, { algorithm: ALGORITHM })
    decoded
  rescue JWT::DecodeError
    nil
  end
end
