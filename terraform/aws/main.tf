
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

variable "region" {
  description = "AWS deployment region"
  type        = string
  default     = "us-east-1"
}

variable "image_url" {
  description = "Docker image stored in Amazon ECR"
  type        = string
}

provider "aws" {
  region = var.region
}

# Create a repository for Docker images
resource "aws_ecr_repository" "dashboard" {
  name         = "environmental-dashboard"
  force_delete = true
}

# IAM role allowing App Runner to access ECR
resource "aws_iam_role" "apprunner_access" {
  name = "environmental-dashboard-apprunner-access"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "build.apprunner.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

# Attach permissions for accessing ECR
resource "aws_iam_role_policy_attachment" "ecr_access" {
  role       = aws_iam_role.apprunner_access.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSAppRunnerServicePolicyForECRAccess"
}

# Host the Flask application
resource "aws_apprunner_service" "dashboard" {
  service_name = "environmental-dashboard"

  source_configuration {
    auto_deployments_enabled = false

    authentication_configuration {
      access_role_arn = aws_iam_role.apprunner_access.arn
    }

    image_repository {
      image_identifier      = var.image_url
      image_repository_type = "ECR"

      image_configuration {
        port = "8080"
      }
    }
  }

  instance_configuration {
    cpu    = "1 vCPU"
    memory = "2 GB"
  }

  depends_on = [
    aws_iam_role_policy_attachment.ecr_access
  ]
}

output "application_url" {
  description = "AWS App Runner application URL"
  value       = "https://${aws_apprunner_service.dashboard.service_url}"
}

output "ecr_repository_url" {
  value = aws_ecr_repository.dashboard.repository_url
}
