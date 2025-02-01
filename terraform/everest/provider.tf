terraform {
  required_providers {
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

provider "helm" {
  kubernetes {
    host     = k0sctl_config.everest.kube_host

    client_certificate     = k0sctl_config.everest.client_cert
    client_key             = k0sctl_config.everest.private_key
    cluster_ca_certificate = k0sctl_config.everest.ca_cert
  }
}

provider "kubernetes" {
  host     = k0sctl_config.everest.kube_host

  client_certificate     = k0sctl_config.everest.client_cert
  client_key             = k0sctl_config.everest.private_key
  cluster_ca_certificate = k0sctl_config.everest.ca_cert
}