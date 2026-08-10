variable "vpc_name" {
  description = "Nom du VPC"
  type        = string
}

variable "subnet_name" {
  description = "Nom du sous-réseau"
  type        = string
}

variable "subnet_cidr" {
  description = "Plage IP du sous-réseau"
  type        = string
}

variable "region" {
  description = "Région GCP"
  type        = string
}
