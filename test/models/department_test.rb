require "test_helper"

class DepartmentTest < ActiveSupport::TestCase
  test "invalido sem nome" do
    department = Department.new(name: nil)
    assert_not department.valid?
  end

  test "valido com nome" do
    department = Department.new(name: "Casa")
    assert department.valid?
  end
end
