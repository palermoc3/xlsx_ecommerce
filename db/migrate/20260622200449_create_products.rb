class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.string :name
      t.text :description
      t.string :brand
      t.decimal :price, precision: 10, scale: 2, null: false
      t.decimal :cost_price, precision: 10, scale: 2, null: false
      t.integer :stock, default: 0, null: false
      t.boolean :active, default: true, null: false
      t.references :category, null: false, foreign_key: true

      t.timestamps
    end
  end
end
