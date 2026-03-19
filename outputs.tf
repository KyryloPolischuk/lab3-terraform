output "vm_ip" {
  value       = google_compute_instance.vm_instance.network_interface[0].access_config[0].nat_ip
  description = "IP-адреса віртуальної машини"
}

output "vm_name" {
  value       = google_compute_instance.vm_instance.name
  description = "Ім'я віртуальної машини"
}

output "image_name" {
  value       = google_compute_instance.vm_instance.boot_disk[0].initialize_params[0].image
  description = "Ім'я образу використаного для створення ВМ"
}

output "service_url" {
  value       = "http://${google_compute_instance.vm_instance.network_interface[0].access_config[0].nat_ip}:${var.web_port}"
  description = "Повна адреса (URL) налаштованого сервісу"
}