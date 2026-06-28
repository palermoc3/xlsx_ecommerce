# test/models/user_test.rb
require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "valido com dados corretos" do
    user = User.create!(
      name: "Ana Lima", 
      email: "ana@example.com", 
      birth_date: 25.years.ago.to_date, 
      state: "SP", # Garantindo formato compatível com sua regra/enum
      cpf: Faker::IdNumber.unique.brazilian_cpf,
      phone: "(11) 99999-9993"
    )
    assert user.valid?, "O usuário deveria ser válido com todos os dados preenchidos"
  end

  test "invalido sem nome" do
    user = User.new(
      name: nil, 
      email: "ana@example.com", 
      birth_date: 25.years.ago.to_date,
      cpf: Faker::IdNumber.unique.brazilian_cpf,
      state: "SP"
    )
    assert_not user.valid?
    assert_includes user.errors[:name], "can't be blank"
  end

  test "invalido com email duplicado" do
    # Usando dados isolados e gerando CPF e telefone fictícios válidos
    User.create!(
      name: "Original", 
      email: "duplicado@example.com", 
      cpf: Faker::IdNumber.unique.brazilian_cpf, 
      phone: Faker::Base.numerify("(##) 9####-####"),
      state: "RJ"
    )
    
    user = User.new(
      name: "Clone", 
      email: "duplicado@example.com", 
      cpf: Faker::IdNumber.unique.brazilian_cpf, 
      phone: Faker::Base.numerify("(##) 9####-####"),
      state: "SP"
    )
    
    assert_not user.valid?
    assert_includes user.errors[:email], "has already been taken"
  end

  test "invalido com telefone duplicado" do
    # Criamos o primeiro usuário com CPF e Telefone gerados dinamicamente
    telefone_comum = "(11) 98888-8888"
    User.create!(
      name: "Usuario Um", 
      email: "um@example.com", 
      phone: telefone_comum, 
      cpf: Faker::IdNumber.unique.brazilian_cpf, 
      state: "SP"
    )

    # Tentamos criar o segundo com o MESMO telefone, mas fornecendo um CPF para não quebrar a constraint de presença
    user_duplicado = User.new(
      name: "Usuario Dois", 
      email: "dois@example.com", 
      phone: telefone_comum, 
      cpf: Faker::IdNumber.unique.brazilian_cpf, # CPF único presente!
      state: "RJ"
    )

    assert_not user_duplicado.valid?, "Deveria ser inválido devido ao telefone duplicado"
    assert_includes user_duplicado.errors[:phone], "has already been taken"
  end
end