class AddPaidOutToCommissions < ActiveRecord::Migration[8.1]
  def change
    add_column :commissions, :paid_out, :boolean, default: false, null: false
  end
end
