variable "region" {
  type    = string
  default = "us-west-2"
}

variable "project_name" {
  type    = string
  default = "minecraft"
}

variable "server_port" {
  type    = number
  default = 25565
}

variable "image_tag" {
  type    = string
  default = "latest"
}

variable "task_cpu" {
  type    = number
  default = 2048
}

variable "task_memory" {
  type    = number
  default = 8192
}

variable "stop_timeout_seconds" {
  type    = number
  default = 120
}

variable "create_iam_roles" {
  type    = bool
  default = true
}

variable "existing_role_name" {
  type    = string
  default = "LabRole"
}
