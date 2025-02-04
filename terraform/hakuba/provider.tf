terraform {
  required_providers {
    proxmox = {
      source = "bpg/proxmox"
      version = "0.70.1"
    }
    k0sctl = {
      source = "Mirantis/k0sctl"
      version = "0.0.3"
    }
    helm = {
      source = "hashicorp/helm"
      version = "2.17.0"
    }
    kubernetes = {
      source = "hashicorp/kubernetes"
      version = "2.35.1"
    }
  }
}

provider "proxmox" {
  endpoint = "https://pve-1:8006/"
  insecure = true
  ssh {
    agent = true
  }

  username = var.proxmox_username
  password = var.proxmox_password
}

# provider "helm" {
#   kubernetes {
#     host     = k0sctl_config.saynlab.kube_host

#     client_certificate     = k0sctl_config.saynlab.client_cert
#     client_key             = k0sctl_config.saynlab.private_key
#     cluster_ca_certificate = k0sctl_config.saynlab.ca_cert
#   }
# }

# provider "kubernetes" {
#   host     = k0sctl_config.saynlab.kube_host

#   client_certificate     = k0sctl_config.saynlab.client_cert
#   client_key             = k0sctl_config.saynlab.private_key
#   cluster_ca_certificate = k0sctl_config.saynlab.ca_cert
# }