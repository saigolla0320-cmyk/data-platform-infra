variable "project" {
  type = string
}

variable "environment" {
  type = string
}

variable "raw_bucket" {
  description = "Raw layer bucket the crawler points at"
  type        = string
}

variable "scripts_bucket" {
  description = "Bucket holding Glue job scripts"
  type        = string
}

variable "glue_role_arn" {
  description = "IAM role Glue assumes"
  type        = string
}
