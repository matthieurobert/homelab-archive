variable "project_name" {
  type = string
}

variable "instances" {
  type = list(object({
    name = string
    node = string
    tags = list(string)
    k8s_role = string
    username = string
    ipv4 = string
    ipv6 = string
  }))
}
