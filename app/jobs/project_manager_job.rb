class ProjectManagerJob < ApplicationJob
  def perform(project_id, action)
    project = Project.find(project_id)
    
    case action
    when 'start'
      start_project(project)
    when 'stop'
      stop_project(project)
    when 'restart'
      stop_project(project)
      sleep 2
      start_project(project)
    else
      raise "Unknown action: #{action}"
    end
  rescue => e
    project&.update!(status: :error)
    Rails.logger.error "ProjectManagerJob failed: #{e.message}"
    raise e
  end

  private

  def start_project(project)
    Rails.logger.info "Starting project: #{project.name}"
    
    # Start databases first
    project.project_databases.each do |db|
      DatabaseManagerJob.perform_async(db.id, 'start')
    end
    
    # Wait a bit for databases to start
    sleep 2
    
    # Start containers
    project.project_containers.each do |container|
      ContainerManagerJob.perform_async(container.id, 'start')
    end
    
    # Check if all containers started successfully
    sleep 5
    
    all_running = project.project_containers.all? do |container|
      container.reload.running?
    end
    
    if all_running
      project.update!(status: :running)
      broadcast_project_update(project)
    else
      project.update!(status: :error)
    end
  end

  def stop_project(project)
    Rails.logger.info "Stopping project: #{project.name}"
    
    # Stop containers first
    project.project_containers.each do |container|
      ContainerManagerJob.perform_async(container.id, 'stop')
    end
    
    sleep 3
    
    # Stop databases
    project.project_databases.each do |db|
      DatabaseManagerJob.perform_async(db.id, 'stop')
    end
    
    project.update!(status: :stopped)
    broadcast_project_update(project)
  end

  def broadcast_project_update(project)
    ActionCable.server.broadcast("projects", {
      action: "update",
      project: {
        id: project.id,
        name: project.name,
        status: project.status,
        resource_usage: project.resource_usage
      }
    })
  end
end 