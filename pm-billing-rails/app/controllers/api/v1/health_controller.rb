module Api
  module V1
    class HealthController < ApplicationController
      skip_before_action :authenticate_user!, only: :index

      def index
        render json: {
          status: "ok",
          service: "pm-billing-rails",
          timestamp: Time.current.iso8601
        }
      end
    end
  end
end
