output "instances_ip" {
  value = [ for vm in proxmox_virtual_environment_vm.vms : vm.ipv4_addresses[1][0] ]
}

output "instances" {
    value = proxmox_virtual_environment_vm.vms
}