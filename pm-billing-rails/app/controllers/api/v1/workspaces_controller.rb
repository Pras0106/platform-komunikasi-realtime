module Api
  module V1
    class WorkspacesController < ApplicationController
      def show
        limits = current_workspace.limits
        max_projects = limits[:max_projects].infinite? ? nil : limits[:max_projects]
        max_members = limits[:max_members].infinite? ? nil : limits[:max_members]

        render json: {
          workspace: {
            id: current_workspace.id,
            name: current_workspace.name,
            slug: current_workspace.slug,
            plan_tier: current_workspace.plan_tier,
            limits: {
              max_projects: max_projects,
              max_members: max_members,
              current_projects: current_workspace.projects.count,
              current_members: current_workspace.users.count
            }
          },
          members: current_workspace.users.order(:created_at).map { |u| serialize_user(u) }
        }
      end
    end
  end
end
