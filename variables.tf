# ──────────────────────────────────────────────
# Variables
# ──────────────────────────────────────────────
# Variables make our configuration reusable.
# You can override them with -var or a .tfvars file.

variable "project_name" {
  description = "Name prefix for all resources"
  type        = string
  default     = "cloud-design"
}

# ── Database Credentials ─────────────────────

variable "inventory_db_user" {
  description = "Username for the inventory database"
  type        = string
  default     = "inventory"
}

variable "inventory_db_password" {
  description = "Password for the inventory database"
  type        = string
  default     = "inventory"
  sensitive   = true
}

variable "inventory_db_name" {
  description = "Database name for inventory"
  type        = string
  default     = "movies"
}

variable "billing_db_user" {
  description = "Username for the billing database"
  type        = string
  default     = "billing"
}

variable "billing_db_password" {
  description = "Password for the billing database"
  type        = string
  default     = "billing"
  sensitive   = true
}

variable "billing_db_name" {
  description = "Database name for billing"
  type        = string
  default     = "orders"
}

# ── Port Variables ───────────────────────────

variable "gateway_port" {
  description = "Port exposed for the API gateway on localhost"
  type        = number
  default     = 3000
}
