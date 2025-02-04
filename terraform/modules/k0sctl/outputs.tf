output "kubeconfig" {
  value = k0sctl_config.k0sctl.kube_yaml
  sensitive = true
}

output "host" {
  value = k0sctl_config.k0sctl.kube_host
}

output "client_cert" {
  value = k0sctl_config.k0sctl.client_cert
}

output "client_key" {
  value = k0sctl_config.k0sctl.private_key
}

output "ca_cert" {
  value = k0sctl_config.k0sctl.ca_cert
}
