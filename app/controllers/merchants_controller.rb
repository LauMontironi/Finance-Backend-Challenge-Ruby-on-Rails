class MerchantsController < ApplicationController

    def index
    merchants = Merchant.all
    
    if merchants.empty?
    render json: { error: "There are no merchants" }, status: :not_found  
        return
    end
    
    render json: merchants, status: :ok  
  end

  


  def show
    merchant = Merchant.find_by(reference: params[:reference])
    if merchant.nil?
      render json: { error: "Merchant not found" }, status: :not_found
      return
    end
    render json: merchant, status: :ok
  end




def create
    merchant = Merchant.find_by(reference: params[:reference])

    if merchant.present?
        render json: { error: "Merchant already exists" }, status: :bad_request
        return
    end
    merchant = Merchant.create!(
        reference: params[:reference],
        email: params[:email],
        live_on: params[:live_on]
    )
    render json: merchant, status: :created
end






end




