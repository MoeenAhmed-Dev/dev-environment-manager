class Project < ApplicationRecord
  has_many :project_containers, dependent: :destroy
  has_many :project_databases, dependent: :destroy
  has_many :environment_variables, dependent: :destroy
  has_many :project_members, dependent: :destroy
  has_many :users, through: :project_members

  validates :name, presence: true, uniqueness: true
  validates :description, presence: true

  enum status: { stopped: 0, starting: 1, running: 2, stopping: 3, error: 4 }

  scope :active, -> { where.not(status: :stopped) }

  def start!
    ProjectManagerJob.perform_async(id, 'start')
    update!(status: :starting)
  end

  def stop!
    ProjectManagerJob.perform_async(id, 'stop')
    update!(status: :stopping)
  end

  def resource_usage
    {
      cpu_percent: project_containers.sum(&:cpu_usage),
      memory_mb: project_containers.sum(&:memory_usage),
      disk_mb: project_containers.sum(&:disk_usage)
    }
  end
end