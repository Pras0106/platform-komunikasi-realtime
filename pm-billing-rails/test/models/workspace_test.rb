require "test_helper"

class WorkspaceTest < ActiveSupport::TestCase
  test "enforces project quota for FREE tier" do
    workspace = Workspace.create!(name: "Free Org", slug: "free-org-#{SecureRandom.hex(4)}", plan_tier: "FREE")
    assert workspace.can_create_project?

    workspace.projects.create!(key: "APP", name: "App One")
    assert_not workspace.can_create_project?
  end

  test "allows multiple projects on PRO tier" do
    workspace = Workspace.create!(name: "Pro Org", slug: "pro-org-#{SecureRandom.hex(4)}", plan_tier: "PRO")
    workspace.projects.create!(key: "APP", name: "App One")
    assert workspace.can_create_project?
  end
end
