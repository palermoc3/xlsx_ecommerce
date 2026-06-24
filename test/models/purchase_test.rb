require "test_helper"

class PurchaseTest < ActiveSupport::TestCase
  def valid_attrs
    {
      user: users(:one),
      purchase_date: Time.current,
      subtotal: 100.00,
      shipping_cost: 10.00,
      discount_amount: 10.00,
      total_amount: 100.00,
      payment_method: :pix,
      status: :paid
    }
  end

  test "valido quando total bate com subtotal + frete - desconto" do
    purchase = Purchase.new(valid_attrs)
    assert purchase.valid?
  end

test "invalido quando total nao bate com a soma" do
  purchase = Purchase.new(valid_attrs.merge(total_amount: 999.00))
  assert_not purchase.valid?
  assert_match(/não bate/, purchase.errors[:total_amount].first)
end

  test "invalido sem subtotal" do
    purchase = Purchase.new(valid_attrs.merge(subtotal: nil))
    assert_not purchase.valid?
  end

  test "coupon e opcional" do
    purchase = Purchase.new(valid_attrs.merge(coupon: nil))
    assert purchase.valid?
  end

  test "valido com diferença de meio centavo por arredondamento" do
  purchase = Purchase.new(valid_attrs.merge(total_amount: 100.004))
  assert purchase.valid? # dentro da tolerância de 0.001 já definida no model
end
end
