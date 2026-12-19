class Subscription < ApplicationRecord
  STATUSES = %w[ACTIVE PAST_DUE CANCELED].freeze

  belongs_to :workspace

  validates :plan_tier, inclusion: { in: Workspace::PLAN_TIERS }
  validates :status, inclusion: { in: STATUSES }
  validates :monthly_price_cents, numericality: { greater_than_or_equal_to: 0 }
end
