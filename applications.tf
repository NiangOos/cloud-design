# ──────────────────────────────────────────────
# Application Containers
# ──────────────────────────────────────────────
# The microservices that contain the business logic.
# Each app connects to its own database.

# ── Docker Images ────────────────────────────

resource "docker_image" "inventory_app" {
  name         = "yoows/inventory-app:v1"
  keep_locally = true
}

resource "docker_image" "billing_app" {
  name         = "yoows/billing-app:v1"
  keep_locally = true
}

# ── Inventory App ────────────────────────────

resource "docker_container" "inventory_app" {
  name  = "inventory-app"
  image = docker_image.inventory_app.image_id

  env = [
    "DB_HOST=inventory-database",
    "DB_USER=${var.inventory_db_user}",
    "DB_PASSWORD=${var.inventory_db_password}",
    "DB_NAME=${var.inventory_db_name}",
    "PORT=8080",
  ]

  networks_advanced {
    name = docker_network.app_network.id
  }

  # App depends on its database being created first
  depends_on = [docker_container.inventory_db]
}

# ── Billing App ──────────────────────────────

resource "docker_container" "billing_app" {
  name  = "billing-app"
  image = docker_image.billing_app.image_id

  env = [
    "POSTGRES_URL=postgres://${var.billing_db_user}:${var.billing_db_password}@billing-db:5432/${var.billing_db_name}",
    "BILLING_QUEUE=billing_queue",
  ]

  networks_advanced {
    name = docker_network.app_network.id
  }

  depends_on = [docker_container.billing_db]
}
