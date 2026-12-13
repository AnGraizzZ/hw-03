resource "yandex_compute_instance" "vm" {
  count       = 2
  name        = "web-${count.index + 1}"
  platform_id = "standard-v3"
  zone        = "ru-central1-a"
  depends_on = [yandex_compute_instance.db]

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

output "vm_external_ips" {
  value = {
    for instance in yandex_compute_instance.vm :
    instance.name => instance.network_interface[0].nat_ip_address
  }
}