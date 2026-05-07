require "test_helper"

class CommissionsControllerTest < ActionDispatch::IntegrationTest

 test "should show commission for a merchant" do
  merchant= Merchant.create!(reference: "TestMerchant", email: "test-merchant@example.com")
  order1 = Order.create!(merchant: merchant, amount: 100, status: "processed")
  order2 = Order.create!(merchant: merchant, amount: 200, status: "processed")
  order3 = Order.create!(merchant: merchant, amount: 300, status: "processed")

  get "/merchant/#{merchant.reference}/commission"
  assert_response :success
  json_response = JSON.parse(response.body)
  assert_equal 5.40, json_response["commission"].to_f

 end 

 test "should show error when merchant with no orders" do
  merchant= Merchant.create!(reference: "TestMerchant", email: "test-merchant@example.com")

  get "/merchant/#{merchant.reference}/commission"
  assert_response :not_found
  json_response = JSON.parse(response.body)
  assert_equal "There are no orders for this merchant", json_response["error"]
 end

 test "should show error when merchant not found" do
  get "/merchant/non-existent-merchant/commission"
  assert_response :not_found
  json_response = JSON.parse(response.body)
  assert_equal "Merchant not found", json_response["error"]
 end

 test "should create commissions for processed orders" do
  merchant= Merchant.create!(reference: "TestMerchant", email: "test-merchant@example.com")
  order1 = Order.create!(merchant: merchant, amount: 100, status: "processed")
  order2 = Order.create!(merchant: merchant, amount: 200, status: "processed")
  order3 = Order.create!(merchant: merchant, amount: 300, status: "pending")

  post "/merchant/#{merchant.reference}/commission"
  assert_response :created
  json_response = JSON.parse(response.body)
  assert_equal 2.85, json_response["total_commission"].to_f
assert_equal 2, json_response["commissions"].length
assert_equal 0.0095, json_response["commissions"][0]["rate"].to_f
assert_equal 0.0095, json_response["commissions"][1]["rate"].to_f
 end

 test "should show error when no new orders to calculate commission" do
  merchant= Merchant.create!(reference: "TestMerchant", email: "test-merchant@example.com")
  order1 = Order.create!(merchant: merchant, amount: 100, status: "processed")
  Commission.create!(merchant: merchant, order: order1, amount_commission: 9.5, rate: 0.0095)

  post "/merchant/#{merchant.reference}/commission"
  assert_response :not_found
  json_response = JSON.parse(response.body)
  assert_equal "No new orders to calculate commission", json_response["error"]
 end
end
