class AddPhoneToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :phone, :string, null: false
    
    # Criamos um índice único para garantir que dois utilizadores não usem o mesmo telefone
    add_index :users, :phone, unique: true
  end
end