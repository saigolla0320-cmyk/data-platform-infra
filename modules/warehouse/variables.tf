variable "project" {
  type = string
}

variable "environment" {
  type = string
}

variable "database_name" {
  type    = string
  default = "analytics"
}

variable "admin_username" {
  type    = string
  default = "admin"
}

variable "admin_password" {
  description = "Pulled from a secret at apply time, not stored in state in plain text"
  type        = string
  sensitive   = true
}

variable "namespace_role_arn" {
  description = "IAM role Redshift uses to read from S3 (COPY commands etc)"
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
