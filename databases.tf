# ──────────────────────────────────────────────
# Database Containers
# ──────────────────────────────────────────────
# Two PostgreSQL databases: one for inventory (movies),
# one for billing (orders).
# Each has a persistent volume so data survives restarts.
# Databases are NOT exposed to the host — only accessible
# within the Docker network (like a private subnet in a VPC).

# ── Docker Images ────────────────────────────

resource "docker_image" "inventory_db" {
  name         = "yoows/inventory-database:v1"
  keep_locally = true
}

resource "docker_image" "billing_db" {
  name         = "yoows/billing-database:v1"
  keep_locally = true
}

# ── Volumes (persistent storage) ─────────────

resource "docker_volume" "inventory_db_data" {
  name = "${var.project_name}-inventory-db-data"
}

resource "docker_volume" "billing_db_data" {
  name = "${var.project_name}-billing-db-data"
}

# ── Inventory Database ───────────────────────

resource "docker_container" "inventory_db" {
  name  = "inventory-database"
  image = docker_image.inventory_db.image_id

  env = [
    "DB_USER=${var.inventory_db_user}",
    "DB_PASSWORD=${var.inventory_db_password}",
    "DB_NAME=${var.inventory_db_name}",
  ]

  volumes {
    volume_name    = docker_volume.inventory_db_data.name
    container_path = "/var/lib/postgresql/data"
  }

  networks_advanced {
    name = docker_network.app_network.id
  }

  # No ports block = not exposed to host (private)
}

# ── Billing Database ─────────────────────────

resource "docker_container" "billing_db" {
  name  = "billing-db"
  image = docker_image.billing_db.image_id

  env = [
    "DB_USER=${var.billing_db_user}",
    "DB_PASSWORD=${var.billing_db_password}",
    "DB_NAME=${var.billing_db_name}",
  ]

  volumes {
    volume_name    = docker_volume.billing_db_data.name
    container_path = "/var/lib/postgresql/data"
  }

  networks_advanced {
    name = docker_network.app_network.id
  }
}
