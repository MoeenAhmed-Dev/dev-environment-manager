class DashboardController < ApplicationController
  def index
    @projects = current_user.projects.includes(
      :project_containers, 
      :project_databases, 
      :environment_variables
    ).order(:name)
    
    @system_stats = calculate_system_stats
    @recent_activity = fetch_recent_activity
  end

  private

  def calculate_system_stats
    {
      total_projects: @projects.count,
      running_projects: @projects.running.count,
      total_containers: ProjectContainer.joins(:project).where(project: @projects).count,
      running_containers: ProjectContainer.joins(:project).where(project: @projects).running.count,
      total_cpu_usage: @projects.sum { |p| p.resource_usage[:cpu_percent] },
      total_memory_usage: @projects.sum { |p| p.resource_usage[:memory_mb] }
    }
  end

  def fetch_recent_activity
    # This would be more sophisticated in a real app
    [
      { action: "Started", target: "E-commerce API", time: 5.minutes.ago },
      { action: "Stopped", target: "Chat Application", time: 1.hour.ago },
      { action: "Created", target: "Analytics Dashboard", time: 2.hours.ago }
    ]
  end
end 