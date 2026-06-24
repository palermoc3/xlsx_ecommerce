require "test_helper"

class CartTest < ActiveSupport::TestCase
  test "valido com usuario" do
    cart = Cart.new(user: users(:two))
    assert cart.valid?
  end

  test "destruir cart remove cart_items associados" do
    cart = carts(:one)
    assert_difference("CartItem.count", -cart.cart_items.count) do
      cart.destroy
    end
  end
end
