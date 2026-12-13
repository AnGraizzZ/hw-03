variable "each_vm" {
  type = list(object(
    {  
        vm_name=string
        cpu=number
        ram=number
        disk_volume=number 
    }))

  default = [
    {
        vm_name     = "main"
      cpu         = 2
      ram         = 2
      disk_volume = 10
    },
    {
      vm_name     = "replica"
      cpu         = 2
      ram         = 2
      disk_volume = 10
    }
  ]
}


resource "yandex_compute_instance" "db" {
  for_each    = { for vm in var.each_vm : vm.vm_name => vm }
  name        = each.value.vm_name
  platform_id = "standard-v3"
  zone        = "ru-central1-a"
  hostname    = each.value.vm_name
  resources {
    cores         = each.value.cpu
    memory        = each.value.ram
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = "fd8ku4v7pbj0tl845bbq" # Ubuntu 26.04 LTS
      size     = each.value.disk_volume
    }
  }

  network_interface {
    subnet_id          = "e9bbg12g2c5haueksloh"
    security_group_ids = ["enp8nddptpkvpsp8cqvq"]
    nat                = true
  }

  scheduling_policy {
    preemptible = true
  }

  metadata = local.vm_metadata
}