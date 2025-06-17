class SystemMonitorJob < ApplicationJob
  def perform
    Rails.logger.info "Running system monitoring"
    
    # Monitor running containers
    Project.active.includes(:project_containers).each do |project|
      project.project_containers.running.each do |container|
        monitor_container(container)
      end
    end
    
    # Broadcast system stats
    broadcast_system_stats
  end

  private

  def monitor_container(container)
    return unless container.docker_container
    
    stats = container.docker_container.stats
    
    # Update container stats (you'd store these in a time-series DB in production)
    Rails.logger.info "Container #{container.name} - CPU: #{container.cpu_usage}%, Memory: #{container.memory_usage}MB"
    
    # Alert if resource usage is too high
    if container.memory_usage > 1000 # 1GB
      Rails.logger.warn "High memory usage for container #{container.name}: #{container.memory_usage}MB"
    end
  rescue => e
    Rails.logger.error "Failed to monitor container #{container.name}: #{e.message}"
  end

  def broadcast_system_stats
    total_cpu = 0
    total_memory = 0
    
    ProjectContainer.running.each do |container|
      total_cpu += container.cpu_usage
      total_memory += container.memory_usage
    end
    
    ActionCable.server.broadcast("system_stats", {
      total_cpu: total_cpu,
      total_memory: total_memory,
      running_containers: ProjectContainer.running.count,
      active_projects: Project.active.count
    })
  end
end 