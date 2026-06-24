class AddIndexesAndConstraints < ActiveRecord::Migration[8.1]
  def change
    add_index :users, :email, unique: true
    add_index :coupons, :code, unique: true
    add_index :purchases, :status
    add_index :purchases, :purchase_date
    add_index :purchases, :payment_method
  end
end
