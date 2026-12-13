locals {
  ssh_public_key = file("~/.ssh/id_ed25519.pub")
  
  vm_metadata = {
    serial-port-enable = 1
    ssh-keys           = "agz:${local.ssh_public_key}"
  }
}