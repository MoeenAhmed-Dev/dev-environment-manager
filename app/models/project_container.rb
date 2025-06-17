class ProjectContainer < ApplicationRecord
  belongs_to :project
  has_many :port_mappings, dependent: :destroy
  has_many :volume_mappings, dependent: :destroy

  validates :name, presence: true
  validates :image, presence: true
  validates :container_id, uniqueness: true, allow_nil: true

  enum status: { stopped: 0, starting: 1, running: 2, stopping: 3, error: 4 }

  def docker_container
    return nil unless container_id
    @docker_container ||= Docker::Container.get(container_id)
  rescue Docker::Error::NotFoundError
    update!(container_id: nil, status: :stopped)
    nil
  end

  def start!
    ContainerManagerJob.perform_async(id, 'start')
    update!(status: :starting)
  end

  def stop!
    ContainerManagerJob.perform_async(id, 'stop')
    update!(status: :stopping)
  end

  def logs(lines: 100)
    return [] unless docker_container
    docker_container.logs(stdout: true, stderr: true, tail: lines).split("\n")
  rescue
    []
  end

  def cpu_usage
    return 0 unless docker_container && running?
    # Simplified - you'd calculate actual CPU usage from Docker stats
    stats = docker_container.stats
    stats.dig('cpu_stats', 'cpu_usage', 'total_usage') || 0
  rescue
    0
  end

  def memory_usage
    return 0 unless docker_container && running?
    stats = docker_container.stats
    (stats.dig('memory_stats', 'usage') || 0) / 1024 / 1024 # Convert to MB
  rescue
    0
  end

  def disk_usage
    # Placeholder - would calculate actual disk usage
    0
  end
end