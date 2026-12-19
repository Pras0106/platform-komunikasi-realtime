class User < ApplicationRecord
  ROLES = %w[OWNER MEMBER].freeze

  belongs_to :workspace
  has_many :assigned_tasks, class_name: "Task", foreign_key: :assignee_id, dependent: :nullify

  has_secure_password

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
  validates :role, inclusion: { in: ROLES }
end
