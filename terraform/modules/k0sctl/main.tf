terraform {
  required_providers {
    k0sctl = {
      source = "Mirantis/k0sctl"
    }
  }
}

resource "k0sctl_config" "k0sctl" {
  metadata {
    name = var.project_name
  }
  spec {
    dynamic "host" {
      for_each = var.instances
      content {
        role = host.value.k8s_role
        hostname = host.value.name
        no_taints = true
        ssh {
          address = host.value.ipv4
          user = host.value.username
          key_path = "~/.ssh/id_rsa"
          port = 22
        }
      }
    }

    k0s {
      version = "v1.31.2+k0s.0"
      config = yamlencode({
        apiVersion = "k0s.k0sproject.io/v1beta1"
        kind = "ClusterConfig"
        metadata = {
          name = var.project_name
        }
        spec = {
          telemetry = {
            enabled = false
          }
          extensions = {
            helm = {
              repositories = [{
                name = "prometheus-helm-charts"
                url = "https://prometheus-community.github.io/helm-charts"
              },
              {
                name = "argocd"
                url = "https://argoproj.github.io/argo-helm"
              }]
              charts = [{
                name = "prometheus-operator-crds"
                chartname = "prometheus-helm-charts/prometheus-operator-crds"
                version = "15.0.0"
                namespace = "default"
              },
              {
                name = "argocd"
                chartname = "argocd/argo-cd"
                version = "7.7.16"
                namespace = "argocd"
              }]
            }
          }
        }
      })
    }
  }
}