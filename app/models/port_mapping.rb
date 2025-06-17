class PortMapping < ApplicationRecord
  belongs_to :project_container

  validates :host_port, presence: true, uniqueness: true
  validates :container_port, presence: true
  validates :protocol, inclusion: { in: %w[tcp udp] }

  def to_docker_format
    "#{host_port}:#{container_port}/#{protocol}"
  end
end 