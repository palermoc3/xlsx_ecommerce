require "test_helper"

class PurchaseFlowTest < ActionDispatch::IntegrationTest
  test "compra completa com multiplos itens mantém integridade financeira" do
    user = users(:one)
    product_a = products(:one)
    product_b = products(:two)

    purchase = Purchase.create!(
      user: user,
      purchase_date: Time.current,
      subtotal: 150.00,
      shipping_cost: 10.00,
      discount_amount: 20.00,
      total_amount: 140.00,
      payment_method: :pix,
      status: :paid
    )

    ItemPurchase.create!(purchase: purchase, product: product_a, quantity: 2, unit_price: 50.00, cost_price: 30.00, subtotal: 100.00)
    ItemPurchase.create!(purchase: purchase, product: product_b, quantity: 1, unit_price: 50.00, cost_price: 25.00, subtotal: 50.00)

    purchase.reload

    assert_equal 2, purchase.item_purchases.count
    assert_equal purchase.item_purchases.sum(:subtotal), purchase.subtotal
    assert_equal purchase.subtotal + purchase.shipping_cost - purchase.discount_amount, purchase.total_amount
  end

  test "deletar produto com item_purchase associado é bloqueado" do
    product = products(:one)
    purchase = purchases(:one)
    ItemPurchase.create!(purchase: purchase, product: product, quantity: 1, unit_price: 10, cost_price: 5, subtotal: 10)

    assert_raises(ActiveRecord::DeleteRestrictionError) { product.destroy }
  end
end
