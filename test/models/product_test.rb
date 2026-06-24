require "test_helper"

class ProductTest < ActiveSupport::TestCase
  test "valido quando price maior que cost_price" do
    product = Product.new(name: "Item", price: 50, cost_price: 30, stock: 10, category: categories(:one))
    assert product.valid?
  end

  test "invalido quando price menor ou igual a cost_price" do
    product = Product.new(name: "Item", price: 30, cost_price: 30, stock: 10, category: categories(:one))
    assert_not product.valid?
    assert_includes product.errors[:price], "deve ser maior que o custo (cost_price) para garantir margem"
  end

  test "invalido com price negativo" do
    product = Product.new(name: "Item", price: -10, cost_price: 5, stock: 10, category: categories(:one))
    assert_not product.valid?
  end

  test "invalido com stock negativo" do
    product = Product.new(name: "Item", price: 50, cost_price: 30, stock: -1, category: categories(:one))
    assert_not product.valid?
  end

  test "invalido sem nome" do
    product = Product.new(name: nil, price: 50, cost_price: 30, stock: 10, category: categories(:one))
    assert_not product.valid?
  end

  test "invalido quando price é exatamente igual a cost_price (sem margem)" do
  product = Product.new(name: "Item", price: 50.00, cost_price: 50.00, stock: 10, category: categories(:one))
  assert_not product.valid?
end

test "valido quando price é 1 centavo maior que cost_price" do
  product = Product.new(name: "Item", price: 50.01, cost_price: 50.00, stock: 10, category: categories(:one))
  assert product.valid?
end
end
