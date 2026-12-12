output "bucket_names" {
  description = "Names of the Cloud Storage buckets created for the active workspace."
  value = [
    google_storage_bucket.bucket_1.name,
    google_storage_bucket.bucket_2.name,
    google_storage_bucket.bucket_3.name,
  ]
}

output "bucket_urls" {
  description = "URLs of the Cloud Storage buckets created for the active workspace."
  value = [
    google_storage_bucket.bucket_1.url,
    google_storage_bucket.bucket_2.url,
    google_storage_bucket.bucket_3.url,
  ]
}
