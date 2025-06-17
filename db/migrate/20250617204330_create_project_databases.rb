class CreateProjectDatabases < ActiveRecord::Migration[7.0]
  def change
    create_table :project_databases do |t|
      t.belongs_to :project, null: false, foreign_key: true
      t.string :name, null: false
      t.integer :database_type, null: false
      t.string :host, default: 'localhost'
      t.integer :port
      t.string :database_name
      t.string :username
      t.string :password_encrypted
      t.text :connection_string
      t.integer :status, default: 0
      t.timestamps
    end

    add_index :project_databases, [:project_id, :name], unique: true
  end
end
