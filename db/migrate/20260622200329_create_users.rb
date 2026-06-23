class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :name
      t.string :email
      t.date :birth_date
      t.integer :gender
      t.integer :state
      t.date :customer_since
      t.boolean :vip

      t.timestamps
    end
  end
end
