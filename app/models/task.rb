class Task < ApplicationRecord
  STATUSES = %w[pending in_progress completed].freeze

  belongs_to :user

  attribute :status, :string, default: "pending"

  validates :title, presence: true, length: { maximum: 120 }
  validates :status, inclusion: { in: STATUSES }
end
