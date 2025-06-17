class CreateEnvironmentVariables < ActiveRecord::Migration[7.0]
  def change
    create_table :environment_variables do |t|
      t.belongs_to :project, null: false, foreign_key: true
      t.string :key, null: false
      t.text :value, null: false
      t.boolean :is_secret, default: false
      t.text :description
      t.timestamps
    end

    add_index :environment_variables, [:project_id, :key], unique: true
  end
end
