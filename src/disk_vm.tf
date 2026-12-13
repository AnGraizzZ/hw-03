resource "yandex_compute_disk" "disks"{
    count = 3
    name     = "disk-name-${count.index + 1}"
    zone     = "ru-central1-a"
    size = 1
} 

resource "yandex_compute_instance" "storage" {
  name        = "storage"
  platform_id = "standard-v3"
  zone        = "ru-central1-a"

  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = "fd8ku4v7pbj0tl845bbq" # Ubuntu 26.04 LTS
      size     = 10
    }
  }

dynamic "secondary_disk" {
  for_each = yandex_compute_disk.disks
  content {
    disk_id = secondary_disk.value.id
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