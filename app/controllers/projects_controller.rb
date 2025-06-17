class ProjectsController < ApplicationController
  before_action :set_project, only: [:show, :edit, :update, :destroy, :start, :stop, :restart]
  before_action :check_project_access, only: [:show, :edit, :update, :destroy, :start, :stop, :restart]

  def index
    @projects = current_user.projects.includes(:project_containers, :project_databases)
                           .order(:name).page(params[:page])
  end

  def show
    @containers = @project.project_containers.includes(:port_mappings, :volume_mappings)
    @databases = @project.project_databases.includes(:database_backups)
    @environment_variables = @project.environment_variables.order(:key)
  end

  def new
    @project = Project.new
    @project.project_containers.build
    @project.project_databases.build
  end

  def create
    @project = Project.new(project_params)
    
    if @project.save
      # Add current user as admin
      @project.project_members.create!(user: current_user, role: :admin)
      
      redirect_to @project, notice: 'Project was successfully created.'
    else
      render :new
    end
  end

  def edit
  end

  def update
    if @project.update(project_params)
      redirect_to @project, notice: 'Project was successfully updated.'
    else
      render :edit
    end
  end

  def destroy
    @project.destroy
    redirect_to projects_url, notice: 'Project was successfully deleted.'
  end

  def start
    @project.start!
    
    respond_to do |format|
      format.html { redirect_to @project, notice: 'Project is starting...' }
      format.json { render json: { status: 'starting' } }
    end
  end

  def stop
    @project.stop!
    
    respond_to do |format|
      format.html { redirect_to @project, notice: 'Project is stopping...' }
      format.json { render json: { status: 'stopping' } }
    end
  end

  def restart
    @project.stop!
    sleep 2
    @project.start!
    
    respond_to do |format|
      format.html { redirect_to @project, notice: 'Project is restarting...' }
      format.json { render json: { status: 'restarting' } }
    end
  end

  private

  def set_project
    @project = current_user.projects.find(params[:id])
  end

  def check_project_access
    unless @project.project_members.exists?(user: current_user)
      redirect_to projects_path, alert: 'Access denied.'
    end
  end

  def project_params
    params.require(:project).permit(
      :name, :description, :docker_compose_path,
      project_containers_attributes: [
        :id, :name, :image, :command, :_destroy,
        port_mappings_attributes: [:id, :host_port, :container_port, :protocol, :_destroy],
        volume_mappings_attributes: [:id, :host_path, :container_path, :mode, :_destroy]
      ],
      project_databases_attributes: [
        :id, :name, :database_type, :host, :port, :database_name, 
        :username, :password_encrypted, :_destroy
      ],
      environment_variables_attributes: [
        :id, :key, :value, :is_secret, :description, :_destroy
      ]
    )
  end
end 