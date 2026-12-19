class CreateInvoices < ActiveRecord::Migration[7.1]
  def change
    create_table :invoices, id: :uuid do |t|
      t.references :workspace, null: false, foreign_key: true, type: :uuid
      t.string :invoice_number, null: false
      t.integer :amount_cents, null: false, default: 0
      t.string :status, null: false, default: "PAID"
      t.timestamptz :issued_at, null: false

      t.timestamps
    end

    add_index :invoices, :invoice_number, unique: true
  end
end
