resource "google_compute_instance" "web" {
  name         = "${var.name}-web"
  machine_type = "e2-medium"
  zone         = var.zone
  tags         = ["web"]

  labels = {
    role = "web"
  }

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  network_interface {
    subnetwork = var.subnetwork
    access_config {}
  }

  metadata = {
    # On utilise directement la variable, plus de fonction file()
    ssh-keys = "ansible:${var.ssh_public_key}"
  }
}
