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

provider "helm" {
  kubernetes {
    host     = module.k0sctl.host

    client_certificate     = module.k0sctl.client_cert
    client_key             = module.k0sctl.client_key
    cluster_ca_certificate = module.k0sctl.ca_cert
  }
}

provider "kubernetes" {
  host     = module.k0sctl.host

  client_certificate     = module.k0sctl.client_cert
  client_key             = module.k0sctl.client_key
  cluster_ca_certificate = module.k0sctl.ca_cert
}