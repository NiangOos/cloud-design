# ──────────────────────────────────────────────
# Docker Network (equivalent of a VPC)
# ──────────────────────────────────────────────
# All containers will be attached to this network
# so they can communicate with each other by name.

resource "docker_network" "app_network" {
  name = "${var.project_name}-network"
}
