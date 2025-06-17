# Development Environment Manager - Rails Views

This document describes the Rails views that have been created for the Development Environment Manager application.

## Overview

The application provides a modern, responsive web interface for managing Docker-based development environments. The views are built using:

- **Tailwind CSS** for styling
- **Alpine.js** for interactive components
- **Font Awesome** for icons
- **ERB templates** for server-side rendering

## View Structure

### Layouts

#### `app/views/layouts/application.html.erb`
- Main application layout with navigation
- Includes Tailwind CSS, Alpine.js, and Font Awesome
- Custom CSS for status indicators and log containers
- Flash message display for notices and alerts

### Shared Components

#### `app/views/shared/_navigation.html.erb`
- Top navigation bar with logo and menu items
- Links to Dashboard and Projects
- User welcome message and logout button
- Active state highlighting for current page

### Dashboard Views

#### `app/views/dashboard/index.html.erb`
- **System Stats Cards**: Display active projects, running containers, CPU usage, and memory usage
- **Projects List**: Shows all projects with their status, containers, and resource usage
- **Recent Activity**: Lists recent actions performed on projects
- **Interactive Elements**: Start/stop buttons, settings links, and status indicators

### Project Views

#### `app/views/projects/index.html.erb`
- **Projects Overview**: Lists all projects with their current status
- **Container Status**: Shows individual container status and port mappings
- **Resource Usage**: Displays CPU and memory usage for each project
- **Action Buttons**: Start, stop, view, and edit buttons for each project

#### `app/views/projects/show.html.erb`
- **Project Header**: Project name, description, and main action buttons
- **Resource Usage Cards**: CPU, memory, and disk usage statistics
- **Containers Section**: Detailed container information with port mappings
- **Databases Section**: Database connections and configuration
- **Environment Variables**: Project environment configuration
- **Logs Modal**: Popup for viewing container logs

#### `app/views/projects/new.html.erb`
- **Project Creation Form**: Comprehensive form for creating new projects
- **Nested Attributes**: Support for containers, databases, and environment variables
- **Port Mappings**: Configuration for container port mappings
- **Volume Mappings**: Configuration for container volume mappings
- **Form Validation**: Error display and validation feedback

#### `app/views/projects/edit.html.erb`
- **Project Edit Form**: Similar to new form but for editing existing projects
- **Pre-populated Fields**: All existing data is pre-filled in the form
- **Nested Editing**: Edit containers, databases, and environment variables
- **Update Actions**: Save changes or cancel and return to project view

### Container Views

#### `app/views/containers/_logs.html.erb`
- **Log Display**: Formatted container logs in a dark terminal-style container
- **Scrollable**: Supports long log output with scrolling
- **Empty State**: Shows message when no logs are available

## Features

### Status Indicators
- **Running**: Green dot with smooth animation
- **Stopped**: Red dot
- **Starting/Stopping**: Yellow dot with pulsing animation
- **Error**: Dark red dot

### Interactive Elements
- **Real-time Updates**: Auto-refresh project status every 30 seconds
- **AJAX Actions**: Start/stop projects and containers without page reload
- **Modal Dialogs**: Container logs displayed in modal popups
- **Form Validation**: Client and server-side validation with error display

### Responsive Design
- **Mobile-friendly**: Responsive grid layouts that work on all screen sizes
- **Touch-friendly**: Large buttons and touch targets for mobile devices
- **Progressive Enhancement**: Works without JavaScript, enhanced with it

## JavaScript Integration

### `app/javascript/application.js`
- **Auto-refresh**: Updates project status every 30 seconds
- **AJAX Functions**: Functions for starting/stopping projects and viewing logs
- **CSRF Protection**: Proper CSRF token handling for AJAX requests
- **Error Handling**: Graceful error handling for failed requests

### API Endpoints
- **`/api/v1/projects`**: JSON endpoint for project status updates
- **`/projects/:id/containers/:id/logs`**: Container logs endpoint
- **Project Actions**: Start, stop, and restart endpoints

## Styling

### Custom CSS Classes
- `.status-indicator`: Base class for status dots
- `.status-running`, `.status-stopped`, etc.: Status-specific styling
- `.log-container`: Terminal-style log display
- `.pulse`: Animation for starting/stopping states

### Color Scheme
- **Primary**: Blue (#3B82F6) for buttons and links
- **Success**: Green (#10B981) for running status
- **Warning**: Yellow (#F59E0B) for starting/stopping status
- **Error**: Red (#EF4444) for stopped status
- **Neutral**: Gray scale for text and backgrounds

## Usage

1. **Dashboard**: Visit `/` to see the main dashboard with system stats and project overview
2. **Projects**: Visit `/projects` to see all projects
3. **Create Project**: Click "New Project" to create a new development environment
4. **Manage Project**: Click on a project to view details and manage containers
5. **View Logs**: Click "Logs" button on any container to view real-time logs

## Dependencies

The views require the following dependencies to be properly configured:

- Rails 7+ with importmaps
- Tailwind CSS (via CDN)
- Alpine.js (via CDN)
- Font Awesome (via CDN)
- Devise for authentication
- Docker gem for container management

## Notes

- The linter errors shown are related to ERB template syntax and are expected in Rails applications
- All views are designed to work with the existing models and controllers
- The interface is optimized for development workflow efficiency
- Real-time updates are handled via AJAX and can be enhanced with ActionCable for WebSocket support 