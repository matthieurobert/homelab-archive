variable "proxmox_username" {
  type = string
  default = "root@pam"
}

variable "proxmox_password" {
  type = string
  default = "root"
}

variable "project_name" {
  type = string
  default = "saynlab-dev"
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
    ipv6 = string
  }))
  default = [
    {
      name = "saynlab-1"
      node = "pve"
      tags = [ "saynlab", "controller+worker", "k0s" ]
      cpu = 4
      memory = 8192
      disk = 100
      k8s_role = "controller+worker"
      ipv4 = "dhcp"
      ipv6 = "dhcp"
    }
  ]
}

variable "ovh_application_key" {
  type = string
}

variable "ovh_application_secret" {
  type = string
}

variable "ovh_consumer_key" {
  type = string
}

variable "tailscale_client_id" {
  type = string
}

variable "tailscale_client_secret" {
  type = string
}

variable "repo_token" {
  type = string
}