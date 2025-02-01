resource "proxmox_virtual_environment_download_file" "ubuntu_cloud_image" {
  url = "https://cloud-images.ubuntu.com/oracular/current/oracular-server-cloudimg-amd64.img"
  file_name = "${var.project_name}-ubuntu-cloud-image.img"
  content_type = "iso"
  datastore_id = "local"
  node_name = "pve"
  overwrite = true
}

data "local_file" "dunder_miflin_ssh_public_key" { 
  filename = "./id_rsa.pub"
}

data "local_file" "pve_ssh_public_key" {
  filename = "./pve_id_rsa.pub"
}

resource "proxmox_virtual_environment_file" "saynlab_cloud_config" {
  content_type = "snippets"
  datastore_id = "local"
  node_name    = "pve"

  source_raw {
    data = <<-EOF
    #cloud-config
    users:
      - default
      - name: ubuntu
        groups:
          - sudo
        shell: /bin/bash
        ssh_authorized_keys:
          - ${trimspace(data.local_file.dunder_miflin_ssh_public_key.content)}
          - ${trimspace(data.local_file.pve_ssh_public_key.content)}
        sudo: ALL=(ALL) NOPASSWD:ALL
    timezone: Europe/Paris
    runcmd:
        - apt update
        - apt install -y qemu-guest-agent net-tools
        - systemctl enable qemu-guest-agent
        - systemctl start qemu-guest-agent
        - echo "done" > /tmp/cloud-config.done
    EOF

    file_name = "${var.project_name}-cloud-config.yaml"
  }
}

resource "proxmox_virtual_environment_vm" "saynlab" {
  for_each = { for instance in var.instances : instance.name => instance }
  name = each.value.name
  node_name = each.value.node
  tags = each.value.tags
  on_boot = true

  cpu {
    cores = each.value.cpu
    type = "x86-64-v2-AES"
  }
  memory {
    dedicated = each.value.memory
  }
  agent {
    enabled = true
  }
  disk {
    interface = "virtio0"
    datastore_id = "local-lvm"
    file_id = proxmox_virtual_environment_download_file.ubuntu_cloud_image.id
    file_format = "raw"
    size = each.value.disk
  }

  network_device {
    bridge = "vmbr0"
  }

  initialization {
    datastore_id = "local-lvm"
    ip_config {
      ipv4 {
        address = each.value.ipv4
      }
      ipv6 {
        address = each.value.ipv6
      }
    }

    user_data_file_id = proxmox_virtual_environment_file.saynlab_cloud_config.id
  }
}

output "instances_ip" {
  value = [ for vm in proxmox_virtual_environment_vm.saynlab : vm.ipv4_addresses[1][0] ]
}

resource "k0sctl_config" "saynlab" {
  depends_on = [ proxmox_virtual_environment_vm.saynlab ]
  metadata {
    name = var.project_name
  }
  spec {
    dynamic "host" {
      for_each = var.instances
      content {
        role = host.value.k8s_role
        # hostname = host.value.name
        no_taints = true
        ssh {
          # address = host.value.ipv4_addresses[1][0]
          address = proxmox_virtual_environment_vm.saynlab[host.value.name].ipv4_addresses[1][0]
          user = "ubuntu"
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
  value = k0sctl_config.saynlab.kube_yaml
  sensitive = true
}
