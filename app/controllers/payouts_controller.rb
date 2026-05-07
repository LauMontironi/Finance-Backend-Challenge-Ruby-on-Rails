class PayoutsController < ApplicationController

def index
  merchant = Merchant.find_by(reference: params[:reference])

  if merchant.nil?
    render json: { error: "Merchant not found" }, status: :not_found
    return
  end

  from = params[:from] ? Time.parse(params[:from]) : 1.week.ago
  to   = params[:to] ? Time.parse(params[:to]) : Time.current

  commissions = merchant.commissions
                        .where(created_at: from..to)
                        .where(paid_out: false)

  if commissions.empty?
    render json: { error: "No commissions in this period" }, status: :not_found
    return
  end

  total_commission = commissions.sum(:amount_commission)

  total_payout = commissions.joins(:order)
                          .sum("orders.amount - commissions.amount_commission").to_d


  render json: {
    from: from,
    to: to,
    total_commission: total_commission,
    total_payout: total_payout
  }, status: :ok
end


def mark_paid
  merchant = Merchant.find_by(reference: params[:reference])

  if merchant.nil?
    render json: { error: "Merchant not found" }, status: :not_found
    return
  end

  from = params[:from] ? Time.parse(params[:from]) : 1.week.ago
  to   = params[:to] ? Time.parse(params[:to]) : Time.current

  commissions = merchant.commissions
                        .where(created_at: from..to)
                        .where(paid_out: false)

  if commissions.empty?
    render json: { error: "No commissions in this period" }, status: :not_found
    return
  end

  count = commissions.count
  payout = commissions.joins(:order)
                    .sum("orders.amount - commissions.amount_commission").to_d


  commissions.update_all(paid_out: true)

  render json: { 
    message: "Commissions marked as paid" ,
    commissions_paid: count,
    total_payout: payout
  }, status: :ok
end

def weekly_summary
  merchant = Merchant.find_by(reference: params[:reference])

  if merchant.nil?
    render json: { error: "Merchant not found" }, status: :not_found
    return
  end

  from = params[:from] ? Time.parse(params[:from]) : 1.month.ago
  to   = params[:to] ? Time.parse(params[:to]) : Time.current

  commissions = merchant.commissions
                        .where(created_at: from..to)
                        .where(paid_out: true)
                        .joins(:order)
                        .includes(:order)

  grouped = commissions.group_by { |c| c.created_at.beginning_of_week }

  summary = grouped.map do |week_start, week_commissions|
    total_commission = week_commissions.sum(&:amount_commission)
    total_payout = week_commissions.sum { |c| c.order.amount - c.amount_commission }

    {
      week: week_start.to_date,
      commissions_count: week_commissions.count,
      total_commission: total_commission.to_f.round(2),
      total_payout: total_payout.to_f.round(2)
    }
  end

  render json: { weekly_summary: summary }, status: :ok
end

end