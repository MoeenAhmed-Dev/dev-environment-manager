class CreatePortMappings < ActiveRecord::Migration[7.0]
  def change
    create_table :port_mappings do |t|
      t.belongs_to :project_container, null: false, foreign_key: true
      t.integer :host_port, null: false
      t.integer :container_port, null: false
      t.string :protocol, default: 'tcp'
      t.timestamps
    end

    add_index :port_mappings, :host_port, unique: true
  end
end
