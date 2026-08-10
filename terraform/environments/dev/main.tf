terraform {
  backend "gcs" {
    bucket = "devops-voting-1786032051-tfstate"
    prefix = "terraform/state"
  }
}

provider "google" {
  project = var.project_id
  region  = "europe-west1"
}

module "network" {
  source      = "../../modules/network"
  vpc_name    = "devops-voting-vpc"
  subnet_name = "devops-voting-subnet"
  subnet_cidr = "10.10.0.0/24"
  region      = "europe-west1"
}

module "sql" {
  source      = "../../modules/sql"
  name        = "devops-vote"
  region      = "europe-west1"
  db_password = "SuperSecretPassword123!"
}

module "compute" {
  source           = "../../modules/compute"
  name             = "devops-vote"
  zone             = "europe-west1-b"
  subnetwork       = module.network.subnet_id
  ssh_public_key   = "~/.ssh/gcp_ansible.pub"
}
