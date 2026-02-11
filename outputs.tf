# ──────────────────────────────────────────────
# Outputs
# ──────────────────────────────────────────────
# Outputs display useful information after 'terraform apply'.
# They make it easy to find access URLs and resource names.

output "api_gateway_url" {
  description = "URL to access the API Gateway"
  value       = "http://localhost:${var.gateway_port}"
}

output "network_name" {
  description = "Name of the Docker network"
  value       = docker_network.app_network.name
}

output "containers" {
  description = "List of all deployed containers"
  value = {
    api_gateway  = docker_container.api_gateway.name
    inventory_app = docker_container.inventory_app.name
    billing_app  = docker_container.billing_app.name
    inventory_db = docker_container.inventory_db.name
    billing_db   = docker_container.billing_db.name
  }
}
