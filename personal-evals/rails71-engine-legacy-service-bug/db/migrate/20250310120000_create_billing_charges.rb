# frozen_string_literal: true

class CreateBillingCharges < ActiveRecord::Migration[7.1]
  def change
    create_table :billing_charges do |t|
      t.string :stripe_charge_id, null: false
      t.integer :amount_cents, null: false
      t.integer :refunded_cents, null: false, default: 0
      t.timestamps
    end
    add_index :billing_charges, :stripe_charge_id, unique: true
  end
end
