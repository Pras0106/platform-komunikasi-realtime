module Api
  module V1
    class TasksController < ApplicationController
      before_action :set_task, only: %i[show update destroy]

      def index
        scope = Task.joins(:project)
                    .includes(:assignee, :project)
                    .where(projects: { workspace_id: current_workspace.id })

        scope = scope.where(project_id: params[:project_id]) if params[:project_id].present?
        tasks = scope.order(:position, :created_at)

        render json: { tasks: tasks.map { |t| serialize_task(t) } }
      end

      def show
        render json: { task: serialize_task(@task) }
      end

      def create
        project = current_workspace.projects.find_by(id: params[:project_id]) ||
                  current_workspace.projects.first

        return render json: { error: "Project not found" }, status: :not_found unless project

        task = project.tasks.new(task_params)
        task.position ||= project.tasks.where(status: task.status || "BACKLOG").count

        if task.save
          render json: { task: serialize_task(task) }, status: :created
        else
          render json: { errors: task.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        previous_status = @task.status

        if @task.update(task_params)
          if previous_status != @task.status
            PhoenixWebhookClient.notify_ticket_moved(
              task: @task,
              actor: current_user,
              previous_status: previous_status
            )
          end

          render json: { task: serialize_task(@task) }
        else
          render json: { errors: @task.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        @task.destroy
        head :no_content
      end

      private

      def set_task
        @task = Task.joins(:project)
                    .includes(:assignee, :project)
                    .where(projects: { workspace_id: current_workspace.id })
                    .find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Task not found" }, status: :not_found
      end

      def task_params
        params.permit(:title, :description, :status, :priority, :position, :assignee_id, :ticket_code)
      end

      def serialize_task(task)
        {
          id: task.id,
          project_id: task.project_id,
          project_key: task.project.key,
          assignee_id: task.assignee_id,
          assignee_name: task.assignee&.name,
          ticket_code: task.ticket_code,
          title: task.title,
          description: task.description,
          status: task.status,
          priority: task.priority,
          position: task.position,
          updated_at: task.updated_at
        }
      end
    end
  end
end
