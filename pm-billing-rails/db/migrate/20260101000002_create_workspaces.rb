class CreateWorkspaces < ActiveRecord::Migration[7.1]
  def change
    create_table :workspaces, id: :uuid do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.string :plan_tier, null: false, default: "FREE"

      t.timestamps
    end

    add_index :workspaces, :slug, unique: true
  end
end
