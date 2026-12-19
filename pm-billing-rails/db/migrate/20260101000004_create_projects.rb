class CreateProjects < ActiveRecord::Migration[7.1]
  def change
    create_table :projects, id: :uuid do |t|
      t.references :workspace, null: false, foreign_key: true, type: :uuid
      t.string :key, null: false
      t.string :name, null: false
      t.text :description

      t.timestamps
    end

    add_index :projects, %i[workspace_id key], unique: true
  end
end
