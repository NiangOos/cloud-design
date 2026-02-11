# ──────────────────────────────────────────────
# API Gateway
# ──────────────────────────────────────────────
# The single entry point for all external requests.
# Routes traffic to inventory-app and billing-app.
# This is the ONLY container exposed to the host.

resource "docker_image" "api_gateway" {
  name         = "yoows/api-gateway:v1"
  keep_locally = true
}

resource "docker_container" "api_gateway" {
  name  = "api-gateway"
  image = docker_image.api_gateway.image_id

  env = [
    "INVENTORY_APP_URL=http://inventory-app:8080",
    "BILLING_QUEUE=billing_queue",
    "PORT=3000",
  ]

  # Only the gateway is exposed to the outside world
  ports {
    internal = 3000
    external = var.gateway_port
  }

  networks_advanced {
    name = docker_network.app_network.id
  }

  # Gateway depends on all backend services
  depends_on = [
    docker_container.inventory_app,
    docker_container.billing_app,
  ]
}
