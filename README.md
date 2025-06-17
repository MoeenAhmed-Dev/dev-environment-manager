# Development Environment Manager

A powerful Rails application that simplifies Docker-based development environment management for teams and individual developers.

## 🎯 The Problem It Solves

Modern development workflows are complex. Developers constantly struggle with:

- **Environment Switching** - Moving between projects with different Ruby versions, databases, and dependencies
- **Docker Complexity** - Managing multiple containers, networks, and volumes across projects
- **Database Juggling** - Switching between different PostgreSQL/MySQL instances and managing test data
- **Team Consistency** - Ensuring everyone has the same development setup
- **Resource Management** - Containers consuming system resources when not needed

This application provides a centralized, visual interface to manage all these challenges efficiently.

## ✨ Core Features

### 🏠 Project Dashboard
- **Visual Overview**: See all your development projects at a glance
- **Status Indicators**: Real-time running/stopped/error states with color-coded indicators
- **Resource Monitoring**: Live CPU, memory, and disk usage tracking
- **Quick Controls**: Start/stop entire project stacks with one click

### 🐳 Container Management
- **Template Library**: Pre-configured Docker compositions for common stacks
  - Rails + PostgreSQL + Redis
  - Node.js + MongoDB
  - Python + Django + PostgreSQL
  - And many more...
- **Visual Container Builder**: Drag-and-drop interface for custom Docker setups
- **Health Monitoring**: Real-time container status, logs, and performance metrics
- **Port Management**: Automatic port assignment and conflict resolution

### 🗄️ Database Administration
- **Multi-Database Support**: Manage PostgreSQL, MySQL, Redis, and MongoDB instances
- **Data Seeding**: Upload and manage seed data sets for different environments
- **Backup/Restore**: Automated backups with easy restore points
- **Query Interface**: Built-in database browser and query runner

### ⚙️ Environment Configuration
- **Environment Variables Manager**: Secure storage and injection of ENV vars
- **Configuration Templates**: Reusable configs for different project types
- **Secrets Management**: Encrypted storage for API keys and database credentials
- **Version Management**: Handle different Ruby, Node, Python versions per project

### 👥 Team Collaboration
- **Shared Environments**: Team members access the same development setup
- **Environment Sharing**: Export/import project configurations
- **Access Control**: Role-based permissions for different team members
- **Activity Logging**: Track who started/stopped what and when

## 🚀 Quick Start

### Prerequisites
- Ruby 3.3.0+
- Rails 7.1.5+
- Docker and Docker Compose
- PostgreSQL
- Redis

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd development-environment-manager
   ```

2. **Install dependencies**
   ```bash
   bundle install
   ```

3. **Set up the database**
   ```bash
   rails db:create
   rails db:migrate
   rails db:seed
   ```

4. **Start the application**
   ```bash
   rails server
   ```

5. **Visit the application**
   Open your browser and navigate to `http://localhost:3000`

## 📖 Usage Guide

### Getting Started
1. **Dashboard**: Visit the main dashboard to see an overview of all your projects
2. **Create Project**: Click "New Project" to set up a new development environment
3. **Choose Template**: Select from pre-configured templates or create a custom setup
4. **Configure**: Set environment variables, port mappings, and database connections
5. **Launch**: Start your environment with one click

### Managing Projects
- **Start/Stop**: Use the dashboard controls to start or stop entire project stacks
- **Monitor Resources**: Watch real-time resource usage in the project view
- **View Logs**: Access container logs through the web interface
- **Database Management**: Use the built-in database browser for queries and data management

### Team Collaboration
- **Share Configurations**: Export project configurations for team members
- **Access Control**: Set up user roles and permissions
- **Activity Tracking**: Monitor who is working on what environments

## 🏗️ Architecture

### Technology Stack
- **Backend**: Ruby on Rails 7.1.5
- **Database**: PostgreSQL
- **Container Management**: Docker API
- **Background Jobs**: Sidekiq with Redis
- **Frontend**: Tailwind CSS, Alpine.js, Font Awesome
- **Authentication**: Devise (planned)

### Key Models
- **Project**: Main project entity with containers, databases, and configurations
- **ProjectContainer**: Individual container management with health monitoring
- **ProjectDatabase**: Database instances and connections
- **EnvironmentVariable**: Secure environment variable storage
- **PortMapping**: Container port management and conflict resolution
- **VolumeMapping**: Persistent storage configuration



**Built with ❤️ for developers who want to focus on coding, not environment management.**
