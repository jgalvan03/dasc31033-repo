
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

variable "location" {
  description = "Azure deployment region"
  type        = string
  default     = "eastus"
}

variable "image_url" {
  description = "Docker image URL for the Flask application"
  type        = string
}

provider "azurerm" {
  features {}

  resource_provider_registrations = "none"
}

# Create Azure resource group
resource "azurerm_resource_group" "dashboard" {
  name     = "environmental-dashboard-rg"
  location = var.location
}

# Create Log Analytics workspace
resource "azurerm_log_analytics_workspace" "dashboard" {
  name                = "environmental-dashboard-logs"
  location            = azurerm_resource_group.dashboard.location
  resource_group_name = azurerm_resource_group.dashboard.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

# Create Container Apps environment
resource "azurerm_container_app_environment" "dashboard" {
  name                       = "environmental-dashboard-env"
  location                   = azurerm_resource_group.dashboard.location
  resource_group_name        = azurerm_resource_group.dashboard.name
  log_analytics_workspace_id = azurerm_log_analytics_workspace.dashboard.id
}

# Deploy the Flask application
resource "azurerm_container_app" "dashboard" {
  name                         = "environmental-dashboard"
  container_app_environment_id = azurerm_container_app_environment.dashboard.id
  resource_group_name          = azurerm_resource_group.dashboard.name
  revision_mode                = "Single"

  ingress {
    external_enabled = true
    target_port      = 8080
    transport        = "auto"

    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }

  template {
    min_replicas = 0
    max_replicas = 3

    container {
      name   = "environmental-dashboard"
      image  = var.image_url
      cpu    = 0.5
      memory = "1Gi"
    }
  }
}

output "application_url" {
  description = "Public URL of the Azure application"
  value       = "https://${azurerm_container_app.dashboard.ingress[0].fqdn}"
}
