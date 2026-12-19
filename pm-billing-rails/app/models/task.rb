class Task < ApplicationRecord
  STATUSES = %w[BACKLOG TODO IN_PROGRESS DONE].freeze
  PRIORITIES = %w[LOW MEDIUM HIGH].freeze

  belongs_to :project
  belongs_to :assignee, class_name: "User", optional: true

  validates :ticket_code, presence: true, uniqueness: true
  validates :title, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :priority, inclusion: { in: PRIORITIES }

  before_validation :assign_ticket_code, on: :create

  private

  def assign_ticket_code
    return if ticket_code.present? || project.blank?

    next_number = 101 + project.tasks.count
    loop do
      candidate = "#{project.key}-#{next_number}"
      unless Task.exists?(ticket_code: candidate)
        self.ticket_code = candidate
        break
      end
      next_number += 1
    end
  end
end
