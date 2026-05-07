class CreateMerchants < ActiveRecord::Migration[8.1]
  def change
    create_table :merchants do |t|
      t.string :reference
      t.string :email
      t.date :live_on

      t.timestamps
    end
  end
end
