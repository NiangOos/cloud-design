# ──────────────────────────────────────────────
# Terraform Configuration & Provider
# ──────────────────────────────────────────────
# This block tells Terraform which providers we need.
# A provider is a plugin that lets Terraform manage
# a specific platform (here: Docker).

terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

# Configure the Docker provider.
# By default it connects to the local Docker daemon.
provider "docker" {}
