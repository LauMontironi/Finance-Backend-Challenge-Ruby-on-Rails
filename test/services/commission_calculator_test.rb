require "test_helper"

class CommissionCalculatorTest < ActiveSupport::TestCase
  test "should calculate commission for orders less than 50" do
    order = Order.new(amount: 30)
    assert_equal 0.3, CommissionCalculator.calculate(order)
  end   

  test "should calculate commission for orders between 50 and 300" do
    order = Order.new(amount: 200)
    assert_equal 1.9, CommissionCalculator.calculate(order)
  end   

  test "should calculate commission for orders greater than or equal to 300" do    
    order = Order.new(amount: 500)
    assert_equal 4.25, CommissionCalculator.calculate(order)
  end

  test "should calculate payout amount for orders less than 50" do    
    order = Order.new(amount: 30)
    assert_equal 29.7, CommissionCalculator.payout_amount(order)
  end
end