variable "project" {
  type = string
}

variable "environment" {
  type = string
}

variable "bucket_arns" {
  description = "Bucket ARNs the Glue role is allowed to touch"
  type        = list(string)
}

variable "tags" {
  type    = map(string)
  default = {}
}
