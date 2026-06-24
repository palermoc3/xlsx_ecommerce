require "test_helper"

class CouponTest < ActiveSupport::TestCase
  test "invalido com codigo duplicado" do
    existing = coupons(:one)
    coupon = Coupon.new(code: existing.code, discount_type: :percentage, discount_value: 10)
    assert_not coupon.valid?
  end

  test "invalido sem discount_value" do
    coupon = Coupon.new(code: "NOVO10", discount_type: :percentage, discount_value: nil)
    assert_not coupon.valid?
  end

  test "expired? retorna true quando expires_at no passado" do
    coupon = Coupon.new(code: "VENCIDO", discount_type: :fixed, discount_value: 5, expires_at: 1.day.ago)
    assert coupon.expired?
  end

  test "usable? retorna false quando inativo mesmo sem expirar" do
    coupon = Coupon.new(code: "INATIVO", discount_type: :fixed, discount_value: 5, active: false, expires_at: 1.day.from_now)
    assert_not coupon.usable?
  end

  test "usable? retorna true quando ativo e nao expirado" do
    coupon = Coupon.new(code: "ATIVO", discount_type: :fixed, discount_value: 5, active: true, expires_at: 1.day.from_now)
    assert coupon.usable?
  end

  test "usable? é false quando expirado mesmo se ativo" do
    coupon = Coupon.new(code: "X1", discount_type: :fixed, discount_value: 5, active: true, expires_at: 1.day.ago)
    assert_not coupon.usable?
  end

  test "usable? é true quando sem expires_at definido (cupom sem validade) e ativo" do
    coupon = Coupon.new(code: "X3", discount_type: :fixed, discount_value: 5, active: true, expires_at: nil)
    assert coupon.usable?
  end
end
