class CreateProjectContainers < ActiveRecord::Migration[7.0]
  def change
    create_table :project_containers do |t|
      t.belongs_to :project, null: false, foreign_key: true
      t.string :name, null: false
      t.string :image, null: false
      t.string :container_id
      t.integer :status, default: 0
      t.json :environment_vars, default: {}
      t.json :docker_config, default: {}
      t.text :command
      t.timestamps
    end

    add_index :project_containers, :container_id, unique: true
    add_index :project_containers, [:project_id, :name], unique: true
  end
end
