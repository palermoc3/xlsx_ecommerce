require "test_helper"

class CartItemTest < ActiveSupport::TestCase
  test "valido com quantity positiva" do
    item = CartItem.new(cart: carts(:one), product: products(:one), quantity: 2)
    assert item.valid?
  end

  test "invalido com quantity zero" do
    item = CartItem.new(cart: carts(:one), product: products(:one), quantity: 0)
    assert_not item.valid?
  end

  test "invalido sem quantity" do
    item = CartItem.new(cart: carts(:one), product: products(:one), quantity: nil)
    assert_not item.valid?
  end
end
