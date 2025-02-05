data "local_file" "dunder_miflin_ssh_public_key" { 
  filename = "./id_rsa.pub"
}

data "local_file" "pve_ssh_public_key" {
  filename = "./pve_id_rsa.pub"
}

module "proxmox" {
  source = "../modules/proxmox"

  project_name = var.project_name
  instances = var.instances
  proxmox_ssh_public_key = data.local_file.pve_ssh_public_key.content
  host_ssh_public_key = data.local_file.dunder_miflin_ssh_public_key.content
}

module "k0sctl" {
  source = "../modules/k0sctl"
  depends_on = [ module.proxmox ]

  project_name = var.project_name
  instances = var.instances
}
