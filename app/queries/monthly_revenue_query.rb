class MonthlyRevenueQuery
  def self.call(year:, month:)
    Purchase.where(status: :delivered)
            .where("strftime('%Y', purchase_date) = ? AND strftime('%m', purchase_date) = ?", year.to_s, format("%02d", month))
            .sum(:total_amount)
  end
end
