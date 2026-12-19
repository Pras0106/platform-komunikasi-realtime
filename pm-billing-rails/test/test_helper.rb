ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    parallelize(workers: :number_of_processors)

    def auth_headers_for(user)
      { "Authorization" => "Bearer #{JwtService.encode(user)}" }
    end
  end
end
