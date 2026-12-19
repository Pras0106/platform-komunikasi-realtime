require "test_helper"

class Api::V1::TasksControllerTest < ActionDispatch::IntegrationTest
  setup do
    @workspace = Workspace.create!(name: "Kanban Org", slug: "kanban-#{SecureRandom.hex(4)}", plan_tier: "PRO")
    @user = User.create!(
      workspace: @workspace,
      name: "Budi Santoso",
      email: "budi-#{SecureRandom.hex(4)}@acme.dev",
      password: "password123",
      role: "OWNER"
    )
    @project = @workspace.projects.create!(key: "ENG", name: "Engineering")
    @task = @project.tasks.create!(title: "Test Ticket", status: "TODO", priority: "HIGH")
  end

  test "updates task status and triggers PhoenixWebhookClient" do
    called = false
    original_method = PhoenixWebhookClient.method(:notify_ticket_moved)

    PhoenixWebhookClient.define_singleton_method(:notify_ticket_moved) do |task:, actor:, previous_status: nil|
      called = (task.status == "IN_PROGRESS" && previous_status == "TODO" && actor.id == @user.id)
      true
    end

    patch "/api/v1/tasks/#{@task.id}",
          params: { status: "IN_PROGRESS" },
          headers: auth_headers_for(@user),
          as: :json

    assert_response :success
    assert called
    assert_equal "IN_PROGRESS", @task.reload.status
  ensure
    PhoenixWebhookClient.define_singleton_method(:notify_ticket_moved, original_method)
  end
end
