locals {
  # Перечисляем группы и соответствующие ресурсы (в любом количестве и формате)
  raw_yandex_compute_instance = {
    webservers = yandex_compute_instance.vm      # count (2 или 999 ВМ)
    databases  = yandex_compute_instance.db      # for_each (2 или 999 ВМ)
    storage    = yandex_compute_instance.storage # одиночный ресурс (или тоже список/карта)
  }

  all_vm = {
    for vm_name, inst in local.raw_yandex_compute_instance :
    vm_name => try(
      [inst.name] != null ? [inst] : [], # если есть поле .name — это 1 машина -> [inst]
      tolist(inst),                       # иначе если это список (count) -> список машин
      values(inst)                        # иначе это словарь (for_each) -> список значений
    )
  }
}

resource "local_file" "hosts_templatefile" {
  content = templatefile("${path.module}/hosts.tftpl", {
    webservers = local.all_vm
  })

  filename = "${abspath(path.module)}/hosts.ini"
}
