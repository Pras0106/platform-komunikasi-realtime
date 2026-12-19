class CreateSubscriptions < ActiveRecord::Migration[7.1]
  def change
    create_table :subscriptions, id: :uuid do |t|
      t.references :workspace, null: false, foreign_key: true, type: :uuid, index: { unique: true }
      t.string :plan_tier, null: false, default: "FREE"
      t.string :status, null: false, default: "ACTIVE"
      t.integer :monthly_price_cents, null: false, default: 0
      t.timestamptz :current_period_end, null: false

      t.timestamps
    end
  end
end
