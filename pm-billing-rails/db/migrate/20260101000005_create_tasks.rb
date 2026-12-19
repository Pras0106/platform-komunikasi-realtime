class CreateTasks < ActiveRecord::Migration[7.1]
  def change
    create_table :tasks, id: :uuid do |t|
      t.references :project, null: false, foreign_key: true, type: :uuid
      t.references :assignee, null: true, foreign_key: { to_table: :users }, type: :uuid
      t.string :ticket_code, null: false
      t.string :title, null: false
      t.text :description
      t.string :status, null: false, default: "BACKLOG"
      t.string :priority, null: false, default: "MEDIUM"
      t.integer :position, null: false, default: 0

      t.timestamps
    end

    add_index :tasks, :ticket_code, unique: true
    add_index :tasks, %i[project_id status position]
  end
end
