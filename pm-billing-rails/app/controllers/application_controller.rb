class ApplicationController < ActionController::API
  before_action :authenticate_user!

  attr_reader :current_user

  private

  def authenticate_user!
    header = request.headers["Authorization"].to_s
    token = header.start_with?("Bearer ") ? header.delete_prefix("Bearer ").strip : nil
    claims = token.present? ? JwtService.decode(token) : nil

    if claims && claims["user_id"]
      @current_user = User.includes(:workspace).find_by(id: claims["user_id"])
    end

    render json: { error: "Unauthorized" }, status: :unauthorized unless @current_user
  end

  def current_workspace
    @current_user&.workspace
  end

  def serialize_user(user)
    {
      id: user.id,
      workspace_id: user.workspace_id,
      name: user.name,
      email: user.email,
      role: user.role
    }
  end
end
