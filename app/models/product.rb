class Product < ApplicationRecord
  belongs_to :category
  has_many :item_purchases, dependent: :restrict_with_exception
  has_many :reviews, dependent: :destroy
  has_many :product_views, dependent: :destroy
  has_many :cart_items, dependent: :destroy

  validates :name, presence: true
  validates :price, :cost_price, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :stock, presence: true, numericality: { greater_than_or_equal_to: 0, only_integer: true }
  validate :price_must_be_greater_than_cost

  private

  def price_must_be_greater_than_cost
    return if price.blank? || cost_price.blank?

    if price <= cost_price
      errors.add(:price, "deve ser maior que o custo (cost_price) para garantir margem")
    end
  end
end
