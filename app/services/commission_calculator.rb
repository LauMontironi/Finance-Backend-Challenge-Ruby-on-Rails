require "bigdecimal"
require "bigdecimal/util"

class CommissionCalculator
  def self.rate_for(order)
    amount = order.amount.to_d

    if amount < 50
      0.01
    elsif amount >= 50 && amount < 300
      0.0095
    else
      0.0085
    end
  end

  def self.calculate(order)
    amount = order.amount.to_d
    rate = rate_for(order).to_d

    (amount * rate).round(2, BigDecimal::ROUND_HALF_UP)
  end

  def self.payout_amount(order)
    amount = order.amount.to_d
    commission = calculate(order)

    (amount - commission).round(2, BigDecimal::ROUND_HALF_UP)
  end
end

