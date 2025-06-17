class ProjectDatabase < ApplicationRecord
  belongs_to :project
  has_many :database_backups, dependent: :destroy

  validates :name, presence: true
  validates :database_type, presence: true
  validates :connection_string, presence: true

  enum database_type: { postgresql: 0, mysql: 1, redis: 2, mongodb: 3 }
  enum status: { disconnected: 0, connecting: 1, connected: 2, error: 3 }

  def connection
    case database_type
    when 'postgresql'
      PG.connect(connection_string)
    when 'mysql'
      Mysql2::Client.new(connection_string)
    when 'redis'
      Redis.new(url: connection_string)
    else
      raise "Unsupported database type: #{database_type}"
    end
  rescue => e
    update!(status: :error)
    raise e
  end

  def test_connection
    connection.close if connection.respond_to?(:close)
    update!(status: :connected)
    true
  rescue
    update!(status: :error)
    false
  end
end