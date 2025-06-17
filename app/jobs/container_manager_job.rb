class ContainerManagerJob < ApplicationJob
  def perform(container_id, action)
    container = ProjectContainer.find(container_id)
    
    case action
    when 'start'
      start_container(container)
    when 'stop'
      stop_container(container)
    when 'restart'
      stop_container(container)
      sleep 1
      start_container(container)
    else
      raise "Unknown action: #{action}"
    end
  rescue => e
    container&.update!(status: :error)
    Rails.logger.error "ContainerManagerJob failed: #{e.message}"
    broadcast_container_update(container) if container
    raise e
  end

  private

  def start_container(container)
    Rails.logger.info "Starting container: #{container.name}"
    
    # Build environment variables
    env_vars = build_environment_variables(container)
    
    # Build port mappings
    port_bindings = build_port_bindings(container)
    
    # Build volume mappings
    volume_bindings = build_volume_bindings(container)
    
    # Create and start Docker container
    docker_container = Docker::Container.create(
      'Image' => container.image,
      'Cmd' => container.command&.split(' '),
      'Env' => env_vars,
      'ExposedPorts' => build_exposed_ports(container),
      'HostConfig' => {
        'PortBindings' => port_bindings,
        'Binds' => volume_bindings,
        'RestartPolicy' => { 'Name' => 'unless-stopped' }
      },
      'name' => "devenv_#{container.project.name}_#{container.name}"
    )
    
    docker_container.start
    
    container.update!(
      container_id: docker_container.id,
      status: :running
    )
    
    broadcast_container_update(container)
    
  rescue Docker::Error::NotFoundError => e
    Rails.logger.error "Docker image not found: #{container.image}"
    container.update!(status: :error)
    raise e
  rescue => e
    Rails.logger.error "Failed to start container: #{e.message}"
    container.update!(status: :error)
    raise e
  end

  def stop_container(container)
    Rails.logger.info "Stopping container: #{container.name}"
    
    if container.container_id
      docker_container = Docker::Container.get(container.container_id)
      docker_container.stop
      docker_container.remove
    end
    
    container.update!(
      container_id: nil,
      status: :stopped
    )
    
    broadcast_container_update(container)
    
  rescue Docker::Error::NotFoundError
    # Container already removed
    container.update!(container_id: nil, status: :stopped)
  rescue => e
    Rails.logger.error "Failed to stop container: #{e.message}"
    container.update!(status: :error)
    raise e
  end

  def build_environment_variables(container)
    env_vars = []
    
    # Add container-specific environment variables
    container.environment_vars.each do |key, value|
      env_vars << "#{key}=#{value}"
    end
    
    # Add project-level environment variables
    container.project.environment_variables.each do |env_var|
      value = env_var.is_secret? ? decrypt_secret(env_var.value) : env_var.value
      env_vars << "#{env_var.key}=#{value}"
    end
    
    env_vars
  end

  def build_port_bindings(container)
    port_bindings = {}
    
    container.port_mappings.each do |mapping|
      port_key = "#{mapping.container_port}/#{mapping.protocol}"
      port_bindings[port_key] = [{ 'HostPort' => mapping.host_port.to_s }]
    end
    
    port_bindings
  end

  def build_volume_bindings(container)
    volume_bindings = []
    
    container.volume_mappings.each do |mapping|
      volume_bindings << "#{mapping.host_path}:#{mapping.container_path}:#{mapping.mode}"
    end
    
    volume_bindings
  end

  def build_exposed_ports(container)
    exposed_ports = {}
    
    container.port_mappings.each do |mapping|
      port_key = "#{mapping.container_port}/#{mapping.protocol}"
      exposed_ports[port_key] = {}
    end
    
    exposed_ports
  end

  def decrypt_secret(encrypted_value)
    # Simple decryption - use Rails credentials or proper encryption
    Base64.decode64(encrypted_value)
  rescue
    encrypted_value
  end

  def broadcast_container_update(container)
    ActionCable.server.broadcast("project_#{container.project_id}", {
      action: "container_update",
      container: {
        id: container.id,
        name: container.name,
        status: container.status,
        logs: container.logs(lines: 10)
      }
    })
  end
end 