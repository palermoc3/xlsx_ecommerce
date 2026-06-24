class ItemPurchase < ApplicationRecord
  belongs_to :purchase
  belongs_to :product

  validates :quantity, presence: true, numericality: { greater_than: 0, only_integer: true }
  validates :unit_price, :cost_price, :subtotal, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validate :subtotal_must_match_quantity_times_unit_price

  private

  def subtotal_must_match_quantity_times_unit_price
    return unless quantity && unit_price && subtotal

    expected = quantity * unit_price
    if (subtotal - expected).abs > 0.01
      errors.add(:subtotal, "não bate com quantity * unit_price. Esperado: #{expected}, recebido: #{subtotal}")
    end
  end
end
