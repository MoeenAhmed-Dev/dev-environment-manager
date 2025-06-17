class CreateProjectMembers < ActiveRecord::Migration[7.0]
  def change
    create_table :project_members do |t|
      t.belongs_to :project, null: false, foreign_key: true
      t.belongs_to :user, null: false, foreign_key: true
      t.integer :role, default: 1
      t.timestamps
    end

    add_index :project_members, [:project_id, :user_id], unique: true
  end
end
