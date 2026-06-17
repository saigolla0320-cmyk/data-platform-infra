variable "region" {
  type    = string
  default = "us-east-1"
}

variable "redshift_admin_password" {
  description = "Set via TF_VAR_redshift_admin_password from a secret, never committed"
  type        = string
  sensitive   = true
}
