Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  # Merchants
  get  "/merchants", to: "merchants#index"
  get  "/merchants/:reference", to: "merchants#show"
  post "/merchants", to: "merchants#create"

  # Orders nested by merchant reference
  get  "/merchants/:reference/orders", to: "orders#index"
  post "/merchants/:reference/orders", to: "orders#create"
  patch "/orders/:id/status", to: "orders#update_status"

  # Commissions - challenge original
  get  "/merchant/:reference/commission", to: "commissions#show"
  post "/merchant/:reference/commission", to: "commissions#create"


  get "/merchants/:reference/payouts", to: "payouts#index"

  patch "/merchants/:reference/payouts/mark_paid", to: "payouts#mark_paid"

  get "/merchant/:reference/payouts/weekly_summary", to: "payouts#weekly_summary"

end


