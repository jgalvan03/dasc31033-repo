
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
  default     = "westus2"
}

provider "azurerm" {
  features {}
  resource_provider_registrations = "none"
}

# Resource group
resource "azurerm_resource_group" "dashboard" {
  name     = "environmental-dashboard-rg"
  location = var.location
}

# Container registry for Docker images
resource "azurerm_container_registry" "dashboard" {
  name                = "envdashjgalvan2026"
  resource_group_name = azurerm_resource_group.dashboard.name
  location            = azurerm_resource_group.dashboard.location
  sku                 = "Basic"
  admin_enabled       = true
}

# Application logging
resource "azurerm_log_analytics_workspace" "dashboard" {
  name                = "environmental-dashboard-logs"
  location            = azurerm_resource_group.dashboard.location
  resource_group_name = azurerm_resource_group.dashboard.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

# Container Apps hosting environment

resource "azurerm_container_app_environment" "dashboard" {
  name                       = "environmental-dashboard-env"
  location                   = azurerm_resource_group.dashboard.location
  resource_group_name        = azurerm_resource_group.dashboard.name
  logs_destination           = "log-analytics"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.dashboard.id
}



# Deploy Flask application
resource "azurerm_container_app" "dashboard" {
  name                         = "environmental-dashboard"
  container_app_environment_id = azurerm_container_app_environment.dashboard.id
  resource_group_name          = azurerm_resource_group.dashboard.name
  revision_mode                = "Single"

  secret {
    name  = "registry-password"
    value = azurerm_container_registry.dashboard.admin_password
  }

  registry {
    server               = azurerm_container_registry.dashboard.login_server
    username             = azurerm_container_registry.dashboard.admin_username
    password_secret_name = "registry-password"
  }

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
    max_replicas = 2

    container {
      name   = "environmental-dashboard"
      image  = "${azurerm_container_registry.dashboard.login_server}/environmental-dashboard:v1"
      cpu    = 0.5
      memory = "1Gi"
    }
  }
}

output "application_url" {
  description = "Public URL of the environmental dashboard"
  value       = "https://${azurerm_container_app.dashboard.ingress[0].fqdn}"
}

output "container_registry" {
  value = azurerm_container_registry.dashboard.login_server
}
