class CreateCommissions < ActiveRecord::Migration[8.1]
  def change
    create_table :commissions do |t|
      t.references :merchant, null: false, foreign_key: true
      t.references :order, null: false, foreign_key: true
      t.decimal :amount_commission
      t.decimal :rate

      t.timestamps
    end
  end
end
