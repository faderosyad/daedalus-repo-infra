resource "google_storage_bucket" "bucket_1" {
  project                     = var.project_id[terraform.workspace]
  name                        = "bucket-1-${terraform.workspace}"
  location                    = upper(var.region)
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  dynamic "lifecycle_rule" {
    for_each = var.bucket_1_lifecycle_days[terraform.workspace] == null ? [] : [var.bucket_1_lifecycle_days[terraform.workspace]]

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

resource "google_storage_bucket" "bucket_2" {
  project                     = var.project_id[terraform.workspace]
  name                        = "bucket-2-${terraform.workspace}"
  location                    = upper(var.region)
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  dynamic "lifecycle_rule" {
    for_each = var.bucket_2_lifecycle_days[terraform.workspace] == null ? [] : [var.bucket_2_lifecycle_days[terraform.workspace]]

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

resource "google_storage_bucket" "bucket_3" {
  project                     = var.project_id[terraform.workspace]
  name                        = "bucket-3-${terraform.workspace}"
  location                    = upper(var.region)
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  dynamic "lifecycle_rule" {
    for_each = var.bucket_1_lifecycle_days[terraform.workspace] == null ? [] : [var.bucket_1_lifecycle_days[terraform.workspace]]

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
