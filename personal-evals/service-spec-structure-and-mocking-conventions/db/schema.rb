ActiveRecord::Schema[7.2].define(version: 2026_09_14_083000) do
  enable_extension "plpgsql"

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "membership_tier", default: "free", null: false
    t.datetime "upgraded_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end
end
