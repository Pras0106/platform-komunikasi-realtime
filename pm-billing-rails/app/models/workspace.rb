class Workspace < ApplicationRecord
  PLAN_TIERS = %w[FREE PRO ENTERPRISE].freeze

  PLAN_LIMITS = {
    "FREE" => { max_projects: 1, max_members: 3, price_cents: 0 },
    "PRO" => { max_projects: 10, max_members: 25, price_cents: 4900 },
    "ENTERPRISE" => { max_projects: Float::INFINITY, max_members: Float::INFINITY, price_cents: 19_900 }
  }.freeze

  has_many :users, dependent: :destroy
  has_many :projects, dependent: :destroy
  has_one :subscription, dependent: :destroy
  has_many :invoices, dependent: :destroy

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true
  validates :plan_tier, inclusion: { in: PLAN_TIERS }

  def limits
    PLAN_LIMITS.fetch(plan_tier, PLAN_LIMITS["FREE"])
  end

  def can_create_project?
    projects.count < limits[:max_projects]
  end

  def can_add_member?
    users.count < limits[:max_members]
  end
end
