require "test_helper"

class JwtServiceTest < ActiveSupport::TestCase
  test "encodes and decodes shared JWT payload" do
    workspace = Workspace.create!(name: "JWT Org", slug: "jwt-org-#{SecureRandom.hex(4)}", plan_tier: "PRO")
    user = User.create!(
      workspace: workspace,
      name: "Budi Santoso",
      email: "budi-#{SecureRandom.hex(4)}@acme.dev",
      password: "password123",
      role: "OWNER"
    )

    token = JwtService.encode(user)
    claims = JwtService.decode(token)

    assert_equal user.id, claims["user_id"]
    assert_equal workspace.id, claims["workspace_id"]
    assert_equal "Budi Santoso", claims["name"]
    assert_equal "OWNER", claims["role"]
  end
end
