require "test_helper"

class PayoutsControllerTest < ActionDispatch::IntegrationTest
 
  test "should show payout" do
    merchant= Merchant.create!(reference:"amazon", email:"amazon@example.com", live_on: Date.today)

    order1 = Order.create!(merchant: merchant, amount: 100, status: "processed", created_at: 2.days.ago)
    order2 = Order.create!(merchant: merchant, amount: 200, status: "processed", created_at: 1.day.ago)
    Commission.create!(merchant: merchant, order: order1, amount_commission: 1.90, rate: 0.0095, created_at: 2.days.ago)
    Commission.create!(merchant: merchant, order: order2, amount_commission: 4.25, rate: 0.0085, created_at: 1.day.ago)

    get "/merchants/#{merchant.reference}/payouts"
    assert_response :success
    json_response = JSON.parse(response.body)
    assert_equal 1.90 + 4.25, json_response["total_commission"].to_f
    assert_equal (100 - 1.90) + (200 - 4.25), json_response["total_payout"].to_f
  end

  test "should only show commissions within date range" do
  merchant = Merchant.create!(reference: "amazon", email: "amazon@example.com", live_on: Date.today)
  order1 = Order.create!(merchant: merchant, amount: 100, status: "processed")
  order2 = Order.create!(merchant: merchant, amount: 200, status: "processed")

  # Esta comisión está dentro del rango
  Commission.create!(merchant: merchant, order: order1, amount_commission: 0.95, rate: 0.0095, created_at: 3.days.ago, paid_out: false)
  # Esta está fuera del rango — hace 2 meses
  Commission.create!(merchant: merchant, order: order2, amount_commission: 1.90, rate: 0.0095, created_at: 2.months.ago, paid_out: false)

  get "/merchants/#{merchant.reference}/payouts?from=#{1.week.ago.iso8601}&to=#{Time.current.iso8601}"
  assert_response :success
  json_response = JSON.parse(response.body)
  assert_equal 0.95, json_response["total_commission"].to_f
end

test "should return not found when merchant not found" do
  get "/merchants/non-existent/payouts"
  assert_response :not_found
  json_response = JSON.parse(response.body)
  assert_equal "Merchant not found", json_response["error"]
end

test "should return not found when no commissions in period" do
  merchant = Merchant.create!(reference: "amazon", email: "amazon@example.com", live_on: Date.today)

  get "/merchants/#{merchant.reference}/payouts"
  assert_response :not_found
  json_response = JSON.parse(response.body)
  assert_equal "No commissions in this period", json_response["error"]
end

  test "should mark commissions as paid" do
    merchant= Merchant.create!(reference:"amazon", email:"amazon@example.com", live_on: Date.today)
    order1 = Order.create!(merchant: merchant, amount: 100, status: "processed", created_at: 2.days.ago)
    order2 = Order.create!(merchant: merchant, amount: 500, status: "processed", created_at: 1.day.ago)
    Commission.create!(merchant: merchant, order: order1, amount_commission: 1.90, rate: 0.0095, created_at: 2.days.ago, paid_out: false)
    Commission.create!(merchant: merchant, order: order2, amount_commission: 4.25, rate: 0.0085, created_at: 1.day.ago)

    patch "/merchants/#{merchant.reference}/payouts/mark_paid"
    assert_response :success

    json_response = JSON.parse(response.body)
    assert_equal "Commissions marked as paid", json_response["message"]
    assert_equal 2, json_response["commissions_paid"]
    assert_equal (100 - 1.90) + (500 - 4.25), json_response["total_payout"].to_f
  end


  end



