class OrdersController < ApplicationController

  def index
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

    render json: orders, status: :ok
  end


  def create 
    merchant = Merchant.find_by(reference: params[:reference])

    if merchant.nil? 
        render json: {error:"Merchant does not exist"}, status: :not_found
        return 
    end 
    order = Order.create!(merchant:merchant, amount: params[:amount])

    render json: order, status: :created

    end 



    def update_status
      order = Order.find_by(id: params[:id])

      if order.nil?
        render json: { error: "Order not found" }, status: :not_found
        return
      end

      new_status = params[:status]

      unless Order::VALID_STATUSES.include?(new_status)
        render json: { error: "Invalid status. Valid statuses are: #{Order::VALID_STATUSES.join(', ')}" }, status: :unprocessable_entity
        return
      end

      order.update!(status: new_status)

      render json: order, status: :ok
    end
end







