# Створення Virtual Private Cloud
resource "google_compute_network" "vpc" {
  name                    = "vpc-${var.surname}-${var.name}-${var.variant_num}"
  auto_create_subnetworks = false
}

# Створення підмережі A в зоні A
resource "google_compute_subnetwork" "subnet_a" {
  name          = "subnet-a-${var.surname}-${var.name}-${var.variant_num}"
  ip_cidr_range = var.subnet_a_cidr
  region        = var.region
  network       = google_compute_network.vpc.id
}

# Створення підмережі B в зоні B
resource "google_compute_subnetwork" "subnet_b" {
  name          = "subnet-b-${var.surname}-${var.name}-${var.variant_num}"
  ip_cidr_range = var.subnet_b_cidr
  region        = var.region
  network       = google_compute_network.vpc.id
}

# Налаштування безпеки: дозвіл для SSH
resource "google_compute_firewall" "allow_ssh" {
  name    = "allow-ssh-${var.variant_num}"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
  source_ranges = ["0.0.0.0/0"]
}

# Налаштування безпеки: дозвіл для веб-сервісу
resource "google_compute_firewall" "allow_web" {
  name    = "allow-web-${var.variant_num}"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = [tostring(var.web_port)]
  }
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["web"]
}

# Розгортання інстансу ВМ
resource "google_compute_instance" "vm_instance" {
  name         = "vm-${var.surname}-${var.name}-${var.variant_num}"
  machine_type = "e2-micro"
  zone         = var.zone_a

  # Глобальні теги для всіх ресурсів
  labels = {
    owner   = var.surname
    variant = var.variant_num
  }
  tags = ["web", "lab3"]

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
    }
  }

  network_interface {
    network    = google_compute_network.vpc.name
    subnetwork = google_compute_subnetwork.subnet_a.name
    access_config {}
  }

  # Передача завантажувального скрипта з підстановкою змінних через templatefile
  metadata_startup_script = replace(templatefile("${path.module}/bootstrap.sh", {
    web_port    = var.web_port
    server_name = var.server_name
    doc_root    = var.doc_root
  }), "\r", "")

  metadata = {
    ssh-keys = "${var.ssh_user}:${file(var.ssh_pub_key_path)}"
  }
}