class CreateDatabaseBackups < ActiveRecord::Migration[7.0]
  def change
    create_table :database_backups do |t|
      t.belongs_to :project_database, null: false, foreign_key: true
      t.string :name, null: false
      t.string :file_path
      t.bigint :file_size
      t.boolean :auto_generated, default: false
      t.timestamps
    end
  end
end
