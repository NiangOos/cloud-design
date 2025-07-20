provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)
}

provider "aws" {
  region = var.region
}

locals {
  cluster_name = "cloud-design-${random_string.suffix.result}"
}

resource "random_string" "suffix" {
  length  = 8
  special = false
}
