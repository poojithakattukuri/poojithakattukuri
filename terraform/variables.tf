variable "project_id" {
  type = string
}

variable "region" {
  type    = string
  default = "asia-south1"
}

variable "db_root_password" {
  type      = string
  sensitive = true
}
