class Invoice < ApplicationRecord
  STATUSES = %w[PAID OPEN VOID].freeze

  belongs_to :workspace

  validates :invoice_number, presence: true, uniqueness: true
  validates :amount_cents, numericality: { greater_than_or_equal_to: 0 }
  validates :status, inclusion: { in: STATUSES }
end
