terraform {
  required_providers {
    scaleway = {
      source  = "scaleway/scaleway"
      version = "~> 2.97.0"
    }
  }
}

provider "scaleway" {
  region = var.scaleway_region
  zone   = var.scaleway_zone
}
