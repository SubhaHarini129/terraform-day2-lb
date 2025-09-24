variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "lb_name" {
  type = string
}

variable "frontend_ip_name" {
  type = string
  default = "frontend-ip"
}

variable "backend_pool_name" {
  type = string
  default = "backend-pool"
}

variable "probe_name" {
  type = string
  default = "http-probe"
}

variable "lb_rule_name" {
  type = string
  default = "http-rule"
}

variable "port" {
  type = number
  default = 80
}

