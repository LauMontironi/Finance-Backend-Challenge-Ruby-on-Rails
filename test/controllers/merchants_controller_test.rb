require "test_helper"

class MerchantsControllerTest < ActionDispatch::IntegrationTest
  test "should show all merchants" do
    merchant_1 = Merchant.create!(
      reference: "M001",
      email: "merchant1@email.com",
      live_on: Date.today
    )

    merchant_2 = Merchant.create!(
      reference: "M002",
      email: "merchant2@email.com",
      live_on: Date.today
    )

    get "/merchants"

    assert_response :success

    json_response = JSON.parse(response.body)

    assert_equal 2, json_response.length
    assert_equal merchant_1.reference, json_response[0]["reference"]
    assert_equal merchant_2.reference, json_response[1]["reference"]
  end

  test "should show error when there are no merchants" do
    get "/merchants"

    assert_response :not_found

    json_response = JSON.parse(response.body)

    assert_equal "There are no merchants", json_response["error"]
  end

  test "should show a merchant by reference" do
    merchant_1 = Merchant.create!(
      reference: "M001",
      email: "merchant1@email.com",
      live_on: Date.today
    )

    merchant_2 = Merchant.create!(
      reference: "M002",
      email: "merchant2@email.com",
      live_on: Date.today
    )

    get "/merchants/#{merchant_2.reference}"

    assert_response :success

    json_response = JSON.parse(response.body)

    assert_equal merchant_2.reference, json_response["reference"]
    assert_equal merchant_2.email, json_response["email"]
  end

  test "should show error when merchant is not found" do
    get "/merchants/M003"

    assert_response :not_found

    json_response = JSON.parse(response.body)

    assert_equal "Merchant not found", json_response["error"]
  end

  test "should create a merchant" do
    post "/merchants", params: {
      reference: "M003",
      email: "merchant3@email.com",
      live_on: Date.today
    }

    assert_response :created

    json_response = JSON.parse(response.body)

    assert_equal "M003", json_response["reference"]
    assert_equal "merchant3@email.com", json_response["email"]

    merchant = Merchant.find_by(reference: "M003")
    assert_not_nil merchant
  end
end