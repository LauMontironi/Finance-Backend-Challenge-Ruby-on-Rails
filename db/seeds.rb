Merchant.destroy_all
Order.destroy_all

merchant1 = Merchant.create!(
  reference: "M001",
  email: "merchant1@email.com",
  live_on: Date.today
)

merchant2 = Merchant.create!(
  reference: "M002",
  email: "merchant2@email.com",
  live_on: Date.today
)

Order.create!(merchant: merchant1, amount: 30.0)
Order.create!(merchant: merchant1, amount: 120.0)
Order.create!(merchant: merchant2, amount: 400.0)