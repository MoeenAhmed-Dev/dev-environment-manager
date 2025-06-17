module Api
  module V1
    class ProjectsController < ApplicationController
      before_action :authenticate_user!
      
      def index
        @projects = current_user.projects.includes(:project_containers)
        render json: {
          projects: @projects.map do |project|
            {
              id: project.id,
              name: project.name,
              status: project.status,
              containers: project.project_containers.map do |container|
                {
                  id: container.id,
                  name: container.name,
                  status: container.status,
                  cpu_usage: container.cpu_usage,
                  memory_usage: container.memory_usage
                }
              end
            }
          end
        }
      end
      
      def show
        @project = current_user.projects.find(params[:id])
        render json: {
          project: {
            id: @project.id,
            name: @project.name,
            status: @project.status,
            resource_usage: @project.resource_usage,
            containers: @project.project_containers.map do |container|
              {
                id: container.id,
                name: container.name,
                status: container.status,
                image: container.image,
                cpu_usage: container.cpu_usage,
                memory_usage: container.memory_usage,
                port_mappings: container.port_mappings.map do |mapping|
                  {
                    host_port: mapping.host_port,
                    container_port: mapping.container_port,
                    protocol: mapping.protocol
                  }
                end
              }
            end
          }
        }
      end
    end
  end
end 