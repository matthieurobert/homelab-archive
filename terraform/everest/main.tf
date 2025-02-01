resource "k0sctl_config" "everest" {
  metadata {
    name = var.project_name
  }
  spec {
    host {
        role = "controller+worker"
        no_taints = true
        ssh {
          address = "192.168.1.51"
          user = "root"
          key_path = "~/.ssh/id_rsa"
          port = 22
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
              }]
              charts = [{
                    name = "prometheus-operator-crds"
                    chartname = "prometheus-helm-charts/prometheus-operator-crds"
                    version = "15.0.0"
                    namespace = "default"
              }]
            }
          }
        }
      })
    }
  }
}

resource "helm_release" "argocd" {
  name = "argocd"
  repository = "https://argoproj.github.io/argo-helm"
  chart = "argo-cd"
  namespace = "argocd"
  create_namespace = true
}

output "kubeconfig" {
  value = k0sctl_config.everest.kube_yaml
  sensitive = true
}
