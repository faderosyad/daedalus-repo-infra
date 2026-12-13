output "bucket_names" {
  description = "Cloud Storage bucket names for the active workspace, keyed by purpose."
  value = {
    image = google_storage_bucket.image.name
    data  = google_storage_bucket.data.name
    web   = google_storage_bucket.web.name
  }
}

output "bucket_urls" {
  description = "Cloud Storage bucket URLs for the active workspace, keyed by purpose."
  value = {
    image = google_storage_bucket.image.url
    data  = google_storage_bucket.data.url
    web   = google_storage_bucket.web.url
  }
}
