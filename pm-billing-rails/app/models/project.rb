class Project < ApplicationRecord
  belongs_to :workspace
  has_many :tasks, dependent: :destroy

  validates :key, presence: true, uniqueness: { scope: :workspace_id }
  validates :name, presence: true

  before_validation :normalize_key

  private

  def normalize_key
    self.key = key.to_s.upcase.gsub(/[^A-Z0-9]/, "") if key.present?
  end
end
