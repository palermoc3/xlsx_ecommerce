class Coupon < ApplicationRecord
  has_many :purchases

  enum :discount_type, { percentage: 0, fixed: 1 }

  validates :code, presence: true, uniqueness: true
  validates :discount_value, presence: true, numericality: { greater_than: 0 }

  def expired?
    expires_at.present? && expires_at < Time.current
  end

  def usable?
    active? && !expired?
  end
end
