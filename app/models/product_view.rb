class ProductView < ApplicationRecord
  belongs_to :user
  belongs_to :product
  validates :viewed_at, presence: true
  before_validation -> { self.viewed_at ||= Time.current }
end
