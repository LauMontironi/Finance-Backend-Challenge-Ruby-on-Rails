require "test_helper"

class OrdersControllerTest < ActionDispatch::IntegrationTest
  test "should show all orders for one merchant" do
    merchant = Merchant.create!(
      reference: "amazon",
      email: "amazon@email.com",
      live_on: Date.today
    )

    other_merchant = Merchant.create!(
      reference: "mercadoLibre",
      email: "mercadoLibre@email.com",
      live_on: Date.today
    )

    Order.create!(merchant: merchant, amount: 30.0)
    Order.create!(merchant: merchant, amount: 120.0)
    Order.create!(merchant: other_merchant, amount: 400.0)

    get "/merchants/amazon/orders"

    assert_response :success

    json_response = JSON.parse(response.body)

    assert_equal 2, json_response.length
    assert_equal "30.0", json_response[0]["amount"].to_s
    assert_equal "120.0", json_response[1]["amount"].to_s
  end

  test "should show error when merchant has no orders" do
    Merchant.create!(
      reference: "amazon",
      email: "amazon@email.com",
      live_on: Date.today
    )

    get "/merchants/amazon/orders"

    assert_response :not_found

    json_response = JSON.parse(response.body)

    assert_equal "There are no orders for this merchant", json_response["error"]
  end

  test "should show error when merchant does not exist on index" do
    get "/merchants/unknown/orders"

    assert_response :not_found

    json_response = JSON.parse(response.body)

    assert_equal "Merchant not found", json_response["error"]
  end

  test "should create an order when merchant exists" do
    merchant = Merchant.create!(
      reference: "amazon",
      email: "amazon@email.com",
      live_on: Date.today
    )

    post "/merchants/#{merchant.reference}/orders", params: {
      amount: 300
    }

    assert_response :created

    json_response = JSON.parse(response.body)

    assert_equal "300.0", json_response["amount"].to_s
  end

  test "should show error when merchant does not exist on create" do
    post "/merchants/unknown/orders", params: {
      amount: 300
    }

    assert_response :not_found

    json_response = JSON.parse(response.body)

    assert_equal "Merchant does not exist", json_response["error"]
  end

  test "should create two orders for the same merchant" do
    merchant = Merchant.create!(
      reference: "amazon",
      email: "amazon@email.com",
      live_on: Date.today
    )

    post "/merchants/#{merchant.reference}/orders", params: {
      amount: 300
    }

    assert_response :created

    post "/merchants/#{merchant.reference}/orders", params: {
      amount: 350
    }

    assert_response :created

    orders = merchant.orders.reload

    assert_equal 2, orders.count
    assert_equal 650.0, orders.sum(:amount).to_f
  end
end