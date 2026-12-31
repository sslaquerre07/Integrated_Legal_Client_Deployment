locals {
  is_prod = var.environment == "prod"
  bucket_name = "ilcp-${var.environment}-bucket"
}

resource "google_storage_bucket" "cloud_storage" {
  name                        = local.bucket_name
  storage_class               = "STANDARD"
  location                    = var.region
  uniform_bucket_level_access = true
  force_destroy               = !local.is_prod

  versioning {
    enabled = true
  }
}