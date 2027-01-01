# Network and data services
module "cloud_vpc" {
  source       = "../../modules/cloud_network"
  project_id   = var.project_id
  region       = var.region
  network_name = "stg-vpc"
  subnet_name  = "stg-subnet"
  subnet_cidr  = "10.10.1.0/24"
}

module "cloud_sql" {
  source                = "../../modules/cloud-sql"
  project_id            = var.project_id
  region                = var.region
  vpc_network_self_link = module.cloud_vpc.network_self_link
  db_password_secret_name = "STG_DB_PASSWORD"
}

module "cloud_storage" {
  source      = "../../modules/storage"
  project_id  = var.project_id
  region      = var.region
  environment = "stg"
}