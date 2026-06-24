require "test_helper"

class MonthlyRevenueQueryTest < ActiveSupport::TestCase
  test "soma apenas compras entregues do mês solicitado" do
    user = users(:one)

    Purchase.create!(user: user, purchase_date: Time.zone.local(2026, 3, 10), subtotal: 100, shipping_cost: 0, discount_amount: 0, total_amount: 100, payment_method: :pix, status: :delivered)
    Purchase.create!(user: user, purchase_date: Time.zone.local(2026, 3, 15), subtotal: 50, shipping_cost: 0, discount_amount: 0, total_amount: 50, payment_method: :pix, status: :delivered)
    Purchase.create!(user: user, purchase_date: Time.zone.local(2026, 3, 20), subtotal: 30, shipping_cost: 0, discount_amount: 0, total_amount: 30, payment_method: :pix, status: :cancelled)
    Purchase.create!(user: user, purchase_date: Time.zone.local(2026, 4, 5), subtotal: 200, shipping_cost: 0, discount_amount: 0, total_amount: 200, payment_method: :pix, status: :delivered)

    revenue = MonthlyRevenueQuery.call(year: 2026, month: 3)

    assert_equal 150.0, revenue
  end
end
