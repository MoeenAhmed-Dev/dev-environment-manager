class CreateVolumeMappings < ActiveRecord::Migration[7.0]
  def change
    create_table :volume_mappings do |t|
      t.belongs_to :project_container, null: false, foreign_key: true
      t.string :host_path, null: false
      t.string :container_path, null: false
      t.string :mode, default: 'rw'
      t.timestamps
    end
  end
end
