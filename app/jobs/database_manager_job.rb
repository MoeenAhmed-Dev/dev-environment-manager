class DatabaseManagerJob < ApplicationJob
  def perform(database_id, action)
    database = ProjectDatabase.find(database_id)
    
    case action
    when 'start'
      start_database(database)
    when 'stop'
      stop_database(database)
    when 'backup'
      backup_database(database)
    when 'test_connection'
      test_database_connection(database)
    else
      raise "Unknown action: #{action}"
    end
  rescue => e
    database&.update!(status: :error)
    Rails.logger.error "DatabaseManagerJob failed: #{e.message}"
    raise e
  end

  private

  def start_database(database)
    Rails.logger.info "Starting database: #{database.name}"
    
    # For containerized databases, this would start the database container
    # For now, we'll just test the connection
    if database.test_connection
      database.update!(status: :connected)
    else
      database.update!(status: :error)
    end
  end

  def stop_database(database)
    Rails.logger.info "Stopping database: #{database.name}"
    database.update!(status: :disconnected)
  end

  def backup_database(database)
    Rails.logger.info "Backing up database: #{database.name}"
    
    case database.database_type
    when 'postgresql'
      backup_postgresql(database)
    when 'mysql'
      backup_mysql(database)
    else
      Rails.logger.warn "Backup not implemented for #{database.database_type}"
    end
  end

  def test_database_connection(database)
    Rails.logger.info "Testing database connection: #{database.name}"
    database.test_connection
  end

  def backup_postgresql(database)
    timestamp = Time.current.strftime("%Y%m%d_%H%M%S")
    backup_file = "#{Rails.root}/tmp/backups/#{database.name}_#{timestamp}.sql"
    
    FileUtils.mkdir_p(File.dirname(backup_file))
    
    # This is a simplified version - you'd want to use pg_dump properly
    system("pg_dump #{database.connection_string} > #{backup_file}")
    
    if File.exist?(backup_file)
      database.database_backups.create!(
        name: "Auto backup #{timestamp}",
        file_path: backup_file,
        file_size: File.size(backup_file),
        auto_generated: true
      )
    end
  end

  def backup_mysql(database)
    timestamp = Time.current.strftime("%Y%m%d_%H%M%S")
    backup_file = "#{Rails.root}/tmp/backups/#{database.name}_#{timestamp}.sql"
    
    FileUtils.mkdir_p(File.dirname(backup_file))
    
    # Simplified mysqldump command
    system("mysqldump #{database.connection_string} > #{backup_file}")
    
    if File.exist?(backup_file)
      database.database_backups.create!(
        name: "Auto backup #{timestamp}",
        file_path: backup_file,
        file_size: File.size(backup_file),
        auto_generated: true
      )
    end
  end
end 