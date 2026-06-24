require "test_helper"

class ReviewTest < ActiveSupport::TestCase
test "valido com rating entre 1 e 5" do
  review = Review.new(user: users(:one), product: products(:two), rating: 5, comment: "Otimo")
  assert review.valid?
end

  test "invalido com rating 0" do
    review = Review.new(user: users(:one), product: products(:one), rating: 0)
    assert_not review.valid?
  end

  test "invalido com rating 6" do
    review = Review.new(user: users(:one), product: products(:one), rating: 6)
    assert_not review.valid?
  end

  test "invalido sem rating" do
    review = Review.new(user: users(:one), product: products(:one), rating: nil)
    assert_not review.valid?
  end
end
