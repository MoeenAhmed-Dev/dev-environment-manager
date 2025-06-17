class ContainersController < ApplicationController
  before_action :set_project
  before_action :set_container, only: [:show, :destroy, :start, :stop, :restart, :logs]

  def show
    @logs = @container.logs
  end

  def destroy
    @container.destroy
    redirect_to @project, notice: 'Container was successfully deleted.'
  end

  def start
    @container.start!
    
    respond_to do |format|
      format.html { redirect_to @project, notice: 'Container is starting...' }
      format.json { render json: { status: 'starting' } }
    end
  end

  def stop
    @container.stop!
    
    respond_to do |format|
      format.html { redirect_to @project, notice: 'Container is stopping...' }
      format.json { render json: { status: 'stopping' } }
    end
  end

  def restart
    @container.stop!
    sleep 2
    @container.start!
    
    respond_to do |format|
      format.html { redirect_to @project, notice: 'Container is restarting...' }
      format.json { render json: { status: 'restarting' } }
    end
  end

  def logs
    logs = @container.logs(lines: params[:lines]&.to_i || 100)
    
    respond_to do |format|
      format.html { render partial: 'logs', locals: { logs: logs } }
      format.json { render json: { logs: logs } }
    end
  end

  private

  def set_project
    @project = current_user.projects.find(params[:project_id])
  end

  def set_container
    @container = @project.project_containers.find(params[:id])
  end
end 