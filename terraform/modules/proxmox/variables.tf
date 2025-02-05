variable "project_name" {
  type = string
}

variable "instances" {
  type = list(object({
    name = string
    node = string
    tags = list(string)
    cpu = number
    memory = number
    disk = number
    k8s_role = string
    ipv4 = string
    ipv4_gateway = string
    ipv6 = string
  }))
}

variable "proxmox_ssh_public_key" {
  type = string
}

variable "host_ssh_public_key" {
  type = string
}