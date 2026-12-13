resource "google_storage_bucket" "image" {
  project                     = var.project_id[terraform.workspace]
  name                        = "bucket-image-${terraform.workspace}"
  location                    = upper(var.region)
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  dynamic "lifecycle_rule" {
    for_each = var.bucket_image_lifecycle_days[terraform.workspace] == null ? [] : [var.bucket_image_lifecycle_days[terraform.workspace]]

    content {
      action {
        type = "Delete"
      }

      condition {
        age = lifecycle_rule.value
      }
    }
  }
}

resource "google_storage_bucket" "data" {
  project                     = var.project_id[terraform.workspace]
  name                        = "bucket-data-${terraform.workspace}"
  location                    = upper(var.region)
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  dynamic "lifecycle_rule" {
    for_each = var.bucket_data_lifecycle_days[terraform.workspace] == null ? [] : [var.bucket_data_lifecycle_days[terraform.workspace]]

    content {
      action {
        type = "Delete"
      }

      condition {
        age = lifecycle_rule.value
      }
    }
  }
}

resource "google_storage_bucket" "web" {
  project                     = var.project_id[terraform.workspace]
  name                        = "bucket-web-${terraform.workspace}"
  location                    = upper(var.region)
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  dynamic "lifecycle_rule" {
    for_each = var.bucket_image_lifecycle_days[terraform.workspace] == null ? [] : [var.bucket_image_lifecycle_days[terraform.workspace]]

    content {
      action {
        type = "Delete"
      }

      condition {
        age = lifecycle_rule.value
      }
    }
  }
}

