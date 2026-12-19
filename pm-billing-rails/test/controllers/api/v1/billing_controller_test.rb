require "test_helper"

class Api::V1::BillingControllerTest < ActionDispatch::IntegrationTest
  setup do
    @workspace = Workspace.create!(name: "Billing Org", slug: "billing-#{SecureRandom.hex(4)}", plan_tier: "FREE")
    @user = User.create!(
      workspace: @workspace,
      name: "Budi Santoso",
      email: "budi-#{SecureRandom.hex(4)}@acme.dev",
      password: "password123",
      role: "OWNER"
    )
  end

  test "upgrades plan to PRO and generates a PAID invoice" do
    patch "/api/v1/billing/subscription",
          params: { plan_tier: "PRO" },
          headers: auth_headers_for(@user),
          as: :json

    assert_response :success
    body = JSON.parse(response.body)

    assert_equal "PRO", body["plan_tier"]
    assert_equal 1, body["invoices"].length
    assert_equal 4900, body["invoices"].first["amount_cents"]
    assert_equal "PAID", body["invoices"].first["status"]
  end
end
