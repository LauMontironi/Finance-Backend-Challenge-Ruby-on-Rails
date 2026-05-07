class CommissionsController < ApplicationController
  def show
    merchant = Merchant.find_by(reference: params[:reference])

    if merchant.nil?
      render json: { error: "Merchant not found" }, status: :not_found
      return
    end

    orders = merchant.orders

    if orders.empty?
      render json: { error: "There are no orders for this merchant" }, status: :not_found
      return
    end

    total_commission = orders.sum { |order| CommissionCalculator.calculate(order) }

    render json: { commission: total_commission }, status: :ok
  end

def create
  merchant = Merchant.find_by(reference: params[:reference])

  if merchant.nil?
    render json: { error: "Merchant not found" }, status: :not_found
    return
  end

  orders = merchant.orders
                   .where(status: "processed")
                   .left_outer_joins(:commission)
                   .where(commissions: { id: nil })

  if orders.empty?
    render json: { error: "No new orders to calculate commission" }, status: :not_found
    return
  end

  commissions = []

  ActiveRecord::Base.transaction do
    commissions = orders.map do |order|
      Commission.create!(
        merchant: merchant,
        order: order,
        amount_commission: CommissionCalculator.calculate(order),
        rate: CommissionCalculator.rate_for(order)
      )
    end
  end

  render json: {
    total_commission: commissions.sum(&:amount_commission),
    commissions: commissions
  }, status: :created
end
end 