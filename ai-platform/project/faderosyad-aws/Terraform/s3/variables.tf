variable "region" {
  description = "AWS region hosting the S3 buckets."
  type        = string
  default     = "ap-southeast-3"
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name for each workspace."
  type        = map(string)
  default = {
    dev = "faderosyad-bucket-openbot-dev"
    stg = "faderosyad-bucket-openbot-stg"
    prd = "faderosyad-bucket-openbot-prd"
  }
}

variable "ai_bucket_name" {
  description = "Globally unique AI S3 bucket name for each workspace."
  type        = map(string)
  default = {
    dev = "faderosyad-ai-bucket-dev"
    stg = "faderosyad-ai-bucket-stg"
    prd = "faderosyad-ai-bucket-prd"
  }
}

variable "versioning_enabled" {
  description = "Whether S3 object versioning is enabled for each workspace."
  type        = map(bool)
  default = {
    dev = false
    stg = false
    prd = true
  }
}

variable "expiration_days" {
  description = "Number of days after which objects expire in each workspace. Set to null to disable object expiration."
  type        = map(number)
  default = {
    dev = 3
    stg = 7
    prd = null
  }
}

variable "abort_incomplete_multipart_upload_days" {
  description = "Number of days after which incomplete multipart uploads are aborted."
  type        = number
  default     = 7
}
