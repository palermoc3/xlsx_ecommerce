require "test_helper"

class CategoryTest < ActiveSupport::TestCase
  test "invalido sem nome" do
    category = Category.new(name: nil, department: departments(:one))
    assert_not category.valid?
  end

  test "valido com nome e departamento" do
    category = Category.new(name: "Eletronicos", department: departments(:one))
    assert category.valid?
  end
end
