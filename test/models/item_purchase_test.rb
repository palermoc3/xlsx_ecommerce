require "test_helper"

class ItemPurchaseTest < ActiveSupport::TestCase
  def valid_attrs
    {
      purchase: purchases(:one),
      product: products(:one),
      quantity: 3,
      unit_price: 10.00,
      cost_price: 5.00,
      subtotal: 30.00
    }
  end

  test "valido quando subtotal bate com quantity * unit_price" do
    item = ItemPurchase.new(valid_attrs)
    assert item.valid?
  end

  test "invalido quando subtotal nao bate" do
    item = ItemPurchase.new(valid_attrs.merge(subtotal: 999.00))
    assert_not item.valid?
  end

  test "invalido com quantity zero" do
    item = ItemPurchase.new(valid_attrs.merge(quantity: 0, subtotal: 0))
    assert_not item.valid?
  end

  test "invalido com quantity negativa" do
    item = ItemPurchase.new(valid_attrs.merge(quantity: -1))
    assert_not item.valid?
  end
end
