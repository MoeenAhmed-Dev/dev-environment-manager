class ProjectChannel < ApplicationCable::Channel
  def subscribed
    project = Project.find(params[:project_id])
    
    # Check if user has access to this project
    return reject unless project.project_members.exists?(user: current_user)
    
    stream_from "project_#{project.id}"
    stream_from "project_#{project.id}_containers"
    stream_from "project_#{project.id}_databases"
  end

  def unsubscribed
    # Any cleanup needed when channel is unsubscribed
  end

  def start_project(data)
    project = Project.find(data['project_id'])
    return unless can_manage_project?(project)
    
    project.start!
  end

  def stop_project(data)
    project = Project.find(data['project_id'])
    return unless can_manage_project?(project)
    
    project.stop!
  end

  def start_container(data)
    container = ProjectContainer.find(data['container_id'])
    return unless can_manage_project?(container.project)
    
    container.start!
  end

  def stop_container(data)
    container = ProjectContainer.find(data['container_id'])
    return unless can_manage_project?(container.project)
    
    container.stop!
  end

  private

  def can_manage_project?(project)
    project.project_members.exists?(
      user: current_user,
      role: [:developer, :admin]
    )
  end
end 