# Network and data services
module "cloud_vpc" {
  source       = "../../modules/cloud_network"
  project_id   = var.project_id
  region       = var.region
  network_name = "prd-vpc"
  subnet_name  = "prd-subnet"
  subnet_cidr  = "10.10.2.0/24"
}

module "cloud_storage" {
  source      = "../../modules/storage"
  project_id  = var.project_id
  region      = var.region
  environment = "prd"
}