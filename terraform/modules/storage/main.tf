locals {
  is_prod     = contains(["prd", "prod"], var.environment)
  bucket_name = "ilcp-${var.environment}-bucket"
}

resource "google_storage_bucket" "cloud_storage" {
  for_each                    = toset([var.environment])
  name                        = local.bucket_name
  storage_class               = "STANDARD"
  location                    = var.region
  uniform_bucket_level_access = true
  force_destroy               = !local.is_prod

  versioning {
    enabled = true
  }
}