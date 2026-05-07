# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_04_30_103943) do
  create_table "commissions", force: :cascade do |t|
    t.decimal "amount_commission"
    t.datetime "created_at", null: false
    t.integer "merchant_id", null: false
    t.integer "order_id", null: false
    t.boolean "paid_out", default: false, null: false
    t.decimal "rate"
    t.datetime "updated_at", null: false
    t.index ["merchant_id"], name: "index_commissions_on_merchant_id"
    t.index ["order_id"], name: "index_commissions_on_order_id"
  end

  create_table "merchants", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email"
    t.date "live_on"
    t.string "reference"
    t.datetime "updated_at", null: false
  end

  create_table "orders", force: :cascade do |t|
    t.decimal "amount"
    t.datetime "created_at", null: false
    t.integer "merchant_id", null: false
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.index ["merchant_id"], name: "index_orders_on_merchant_id"
  end

  add_foreign_key "commissions", "merchants"
  add_foreign_key "commissions", "orders"
  add_foreign_key "orders", "merchants"
end
