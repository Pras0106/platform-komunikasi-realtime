module Api
  module V1
    class ProjectsController < ApplicationController
      before_action :set_project, only: %i[show update destroy]

      def index
        projects = current_workspace.projects.order(:created_at)
        render json: { projects: projects.map { |p| serialize_project(p) } }
      end

      def show
        render json: { project: serialize_project(@project) }
      end

      def create
        unless current_workspace.can_create_project?
          return render json: {
            error: "Kuota project untuk paket #{current_workspace.plan_tier} sudah penuh. Silakan upgrade paket."
          }, status: :payment_required
        end

        project = current_workspace.projects.new(project_params)
        if project.save
          render json: { project: serialize_project(project) }, status: :created
        else
          render json: { errors: project.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @project.update(project_params)
          render json: { project: serialize_project(@project) }
        else
          render json: { errors: @project.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        @project.destroy
        head :no_content
      end

      private

      def set_project
        @project = current_workspace.projects.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Project not found" }, status: :not_found
      end

      def project_params
        params.permit(:key, :name, :description)
      end

      def serialize_project(project)
        {
          id: project.id,
          workspace_id: project.workspace_id,
          key: project.key,
          name: project.name,
          description: project.description,
          task_count: project.tasks.count,
          created_at: project.created_at
        }
      end
    end
  end
end
