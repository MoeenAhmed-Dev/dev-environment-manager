class DatabasesController < ApplicationController
  before_action :set_project
  before_action :set_database, only: [:show, :test_connection, :backup, :destroy]

  def show
    @backups = @database.database_backups.order(created_at: :desc).limit(10)
  end

  def test_connection
    if @database.test_connection
      flash[:notice] = 'Database connection successful!'
    else
      flash[:alert] = 'Database connection failed!'
    end
    
    redirect_to [@project, @database]
  end

  def backup
    DatabaseManagerJob.perform_async(@database.id, 'backup')
    
    redirect_to [@project, @database], notice: 'Database backup started...'
  end

  def destroy
    @database.destroy
    redirect_to @project, notice: 'Database configuration was successfully removed.'
  end

  private

  def set_project
    @project = current_user.projects.find(params[:project_id])
  end

  def set_database
    @database = @project.project_databases.find(params[:id])
  end
end 