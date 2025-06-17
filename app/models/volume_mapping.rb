class VolumeMapping < ApplicationRecord
  belongs_to :project_container

  validates :host_path, presence: true
  validates :container_path, presence: true

  def to_docker_format
    "#{host_path}:#{container_path}"
  end
end 