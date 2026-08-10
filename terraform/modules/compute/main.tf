resource "google_compute_instance" "web" {
  name         = "${var.name}-web"
  machine_type = "e2-medium"
  zone         = var.zone
  tags         = ["web"]

  # C'est ici qu'on ajoute le label pour Ansible !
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
    ssh-keys = "ansible:${file(var.ssh_public_key)}"
  }
}
