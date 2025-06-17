class ProjectsChannel < ApplicationCable::Channel
  def subscribed
    # Subscribe to general projects updates
    stream_from "projects_#{current_user.id}"
    
    # Subscribe to system-wide stats
    stream_from "system_stats"
  end

  def unsubscribed
    # Any cleanup needed when channel is unsubscribed
  end

  def receive(data)
    # Handle incoming messages from client
    case data['action']
    when 'ping'
      ActionCable.server.broadcast("projects_#{current_user.id}", {
        action: 'pong',
        timestamp: Time.current.iso8601
      })
    end
  end
end 