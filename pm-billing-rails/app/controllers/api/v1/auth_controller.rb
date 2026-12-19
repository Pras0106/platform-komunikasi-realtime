module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authenticate_user!, only: %i[login demo]

      def login
        user = User.includes(:workspace).find_by(email: params[:email].to_s.downcase.strip)

        if user&.authenticate(params[:password].to_s)
          render json: auth_response(user)
        else
          render json: { error: "Email atau password salah" }, status: :unauthorized
        end
      end

      def demo
        user =
          if params[:email].present?
            User.includes(:workspace).find_by(email: params[:email].to_s.downcase.strip)
          elsif params[:user_id].present?
            User.includes(:workspace).find_by(id: params[:user_id])
          else
            User.includes(:workspace).order(:created_at).first
          end

        if user
          render json: auth_response(user)
        else
          render json: { error: "Demo user tidak ditemukan" }, status: :not_found
        end
      end

      def me
        render json: {
          user: serialize_user(current_user),
          workspace: {
            id: current_workspace.id,
            name: current_workspace.name,
            slug: current_workspace.slug,
            plan_tier: current_workspace.plan_tier
          }
        }
      end

      private

      def auth_response(user)
        {
          token: JwtService.encode(user),
          user: serialize_user(user),
          workspace: {
            id: user.workspace.id,
            name: user.workspace.name,
            slug: user.workspace.slug,
            plan_tier: user.workspace.plan_tier
          }
        }
      end
    end
  end
end
