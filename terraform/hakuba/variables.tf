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
    username = string
    k8s_role = string
    ipv4 = string
    ipv4_gateway = string
    ipv6 = string
  }))
  default = [
    {
      name = "hakuba-1"
      node = "pve"
      tags = [ "hakuba", "controller+worker", "k0s" ]
      cpu = 4
      memory = 8192
      disk = 100
      username = "ubuntu"
      k8s_role = "controller+worker"
      ipv4 = "192.168.1.61"
      ipv4_gateway = "192.168.1.1"
      ipv6 = "dhcp"
    }
  ]
}

variable "proxmox_username" {
  type = string
  default = "root@pam"
}

variable "proxmox_password" {
  type = string
  default = "root"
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