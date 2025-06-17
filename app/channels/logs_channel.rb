class LogsChannel < ApplicationCable::Channel
  def subscribed
    container = ProjectContainer.find(params[:container_id])
    project = container.project
    
    # Check if user has access to this project
    return reject unless project.project_members.exists?(user: current_user)
    
    stream_from "logs_#{container.id}"
    
    # Send initial logs
    ActionCable.server.broadcast("logs_#{container.id}", {
      action: 'logs_connected',
      container_id: container.id,
      timestamp: Time.current.iso8601
    })
  end

  def unsubscribed
    # Any cleanup needed when channel is unsubscribed
  end

  def request_logs(data)
    container = ProjectContainer.find(data['container_id'])
    project = container.project
    
    # Check if user has access to this project
    return unless project.project_members.exists?(user: current_user)
    
    # Trigger log collection and streaming
    container.stream_logs
  end
end 