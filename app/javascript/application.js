// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

// Initialize Alpine.js
document.addEventListener('DOMContentLoaded', function() {
  // Auto-refresh project status every 30 seconds
  setInterval(() => {
    refreshProjectStatus();
  }, 30000);
});

// Function to refresh project status via AJAX
function refreshProjectStatus() {
  fetch('/api/v1/projects')
    .then(response => response.json())
    .then(data => {
      // Update project status indicators
      data.projects.forEach(project => {
        const statusIndicator = document.querySelector(`[data-project-id="${project.id}"] .status-indicator`);
        if (statusIndicator) {
          statusIndicator.className = `status-indicator status-${project.status}`;
        }
      });
    })
    .catch(error => {
      console.log('Error refreshing project status:', error);
    });
}

// Function to show container logs
function showLogs(containerId, projectId) {
  fetch(`/projects/${projectId}/containers/${containerId}/logs`)
    .then(response => response.json())
    .then(data => {
      const logsContent = document.getElementById('logs-content');
      if (logsContent) {
        logsContent.innerHTML = data.logs.map(log => `<div class="text-green-400">${log}</div>`).join('');
        document.getElementById('logs-modal').classList.remove('hidden');
      }
    })
    .catch(error => {
      console.log('Error fetching logs:', error);
    });
}

// Function to hide logs modal
function hideLogs() {
  document.getElementById('logs-modal').classList.add('hidden');
}

// Function to start a project
function startProject(projectId) {
  fetch(`/projects/${projectId}/start`, {
    method: 'PATCH',
    headers: {
      'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content,
      'Content-Type': 'application/json'
    }
  })
  .then(response => response.json())
  .then(data => {
    if (data.status === 'starting') {
      // Update UI to show starting state
      const statusIndicator = document.querySelector(`[data-project-id="${projectId}"] .status-indicator`);
      if (statusIndicator) {
        statusIndicator.className = 'status-indicator status-starting';
      }
    }
  })
  .catch(error => {
    console.log('Error starting project:', error);
  });
}

// Function to stop a project
function stopProject(projectId) {
  fetch(`/projects/${projectId}/stop`, {
    method: 'PATCH',
    headers: {
      'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content,
      'Content-Type': 'application/json'
    }
  })
  .then(response => response.json())
  .then(data => {
    if (data.status === 'stopping') {
      // Update UI to show stopping state
      const statusIndicator = document.querySelector(`[data-project-id="${projectId}"] .status-indicator`);
      if (statusIndicator) {
        statusIndicator.className = 'status-indicator status-stopping';
      }
    }
  })
  .catch(error => {
    console.log('Error stopping project:', error);
  });
}
