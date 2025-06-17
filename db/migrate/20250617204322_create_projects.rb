class CreateProjects < ActiveRecord::Migration[7.0]
  def change
    create_table :projects do |t|
      t.string :name, null: false
      t.text :description
      t.integer :status, default: 0
      t.string :docker_compose_path
      t.json :configuration, default: {}
      t.timestamps
    end

    add_index :projects, :name, unique: true
    add_index :projects, :status
  end
end
