class AddCpfToUsers < ActiveRecord::Migration[8.1]
  def change
    # Adiciona a coluna cpf como string, impedindo valores nulos
    add_column :users, :cpf, :string, null: false

    # Cria o índice único no banco de dados (crucial para performance e segurança)
    add_index :users, :cpf, unique: true
  end
end