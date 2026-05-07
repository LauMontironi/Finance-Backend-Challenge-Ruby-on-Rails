class Order < ApplicationRecord
  belongs_to :merchant
  has_one :commission

  validates :status, presence: true

  VALID_STATUSES = ["pending", "processed"]

  validates :status, inclusion: { in: VALID_STATUSES }
end
