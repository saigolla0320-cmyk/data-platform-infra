variable "project" {
  description = "Project slug used in bucket names"
  type        = string
}

variable "environment" {
  description = "dev / staging / prod"
  type        = string
}

variable "tags" {
  description = "Tags applied to every bucket"
  type        = map(string)
  default     = {}
}
