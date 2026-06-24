require "test_helper"

class ProductViewTest < ActiveSupport::TestCase
  test "preenche viewed_at automaticamente quando ausente" do
    view = ProductView.new(user: users(:one), product: products(:one))
    view.valid?
    assert_not_nil view.viewed_at
  end

  test "valido com viewed_at explicito" do
    view = ProductView.new(user: users(:one), product: products(:one), viewed_at: 2.days.ago)
    assert view.valid?
  end
end
