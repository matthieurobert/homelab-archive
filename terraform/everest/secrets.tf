resource "kubernetes_namespace" "vault" {
  metadata {
    name = "vault"
  }
}

resource "kubernetes_secret" "ovh_api" {
  metadata {
    name      = "ovh-api"
    namespace = kubernetes_namespace.vault.metadata[0].name
  }

  data = {
    application_key    = var.ovh_application_key
    application_secret = var.ovh_application_secret
    consumer_key       = var.ovh_consumer_key
  }
}

resource "kubernetes_secret" "tailscale-creds" {
  metadata {
    name      = "tailscale-creds"
    namespace = kubernetes_namespace.vault.metadata[0].name
  }

  data = {
    client_id = var.tailscale_client_id
    client_secret = var.tailscale_client_secret
  }
}

resource "kubernetes_secret" "homelab-repo" {
  metadata {
    name      = "homelab-repo"
    namespace = "argocd"
    labels = {
      "argocd.argoproj.io/secret-type" = "repository"
    }
  }

  data = {
    name = "homelab"
    url = "https://github.com/matthieurobert/homelab.git"
    username = "matthieurobert"
    password = var.repo_token
    type = "git"
  }
}