class Purchase < ApplicationRecord
  belongs_to :user
  belongs_to :coupon, optional: true
  # Mapeamento do Payment Method (0 = pix, 1 = credit_card...)
  enum :payment_method, { pix: 0, credit_card: 1, debit_card: 2, boleto: 3 }

  # Mapeamento do Status (0 = pending, 1 = paid...)
  enum :status, { pending: 0, paid: 1, shipped: 2, delivered: 3, cancelled: 4 }

  has_many :item_purchases

  # Validações padrão para garantir que os números existam
  validates :subtotal, :shipping_cost, :discount_amount, :total_amount, presence: true, numericality: { greater_than_or_equal_to: 0 }

  # Nossa validação customizada de integridade financeira
  validate :financial_totals_must_match

  private

  def financial_totals_must_match
    # Evita rodar a validação se algum dos campos estiver em branco (já tratado acima)
    return unless subtotal && shipping_cost && discount_amount && total_amount

    # Calcula o valor esperado
    expected_total = subtotal + shipping_cost - discount_amount

    # No ecossistema financeiro, usamos uma tolerância de centavos para evitar problemas de arredondamento de float/decimal
    if (total_amount - expected_total).abs > 0.001
      errors.add(:total_amount, "não bate com a soma de subtotal (+), frete (+) e desconto (-). Esperado: #{expected_total}, recebido: #{total_amount}")
    end
  end
end
