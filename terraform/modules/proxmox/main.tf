terraform {
  required_providers {
    proxmox = {
      source = "bpg/proxmox"
    }
  }
}

resource "proxmox_virtual_environment_download_file" "ubuntu_cloud_image" {
  url = "https://cloud-images.ubuntu.com/oracular/20250130/oracular-server-cloudimg-amd64.img"
  file_name = "${var.project_name}-ubuntu-cloud-image.img"
  content_type = "iso"
  datastore_id = "local"
  node_name = "pve"
  overwrite = false
}

resource "proxmox_virtual_environment_file" "cloud_config" {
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
          - ${trimspace(var.proxmox_ssh_public_key)}
          - ${trimspace(var.host_ssh_public_key)}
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

resource "proxmox_virtual_environment_vm" "vms" {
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
        address = "${each.value.ipv4}/24"
        gateway = each.value.ipv4 == "dhcp" ? "" : each.value.ipv4_gateway
      }
      ipv6 {
        address = each.value.ipv6
      }
    }

    user_data_file_id = proxmox_virtual_environment_file.cloud_config.id
  }
}