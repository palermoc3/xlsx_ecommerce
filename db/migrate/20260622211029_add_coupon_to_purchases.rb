class AddCouponToPurchases < ActiveRecord::Migration[8.1]
  def change
    add_reference :purchases, :coupon, null: true, foreign_key: true
  end
end
