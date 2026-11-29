variable "region" {
  type    = string
  default = "us-ashburn-1"
}

variable "compartment_ocid" {
  type = string
}

variable "my_ip_cidr" {
  type = string
}

variable "domain" {
  type = string
}

variable "n8n_version" {
  type    = string
  default = "2.49.8"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/id_ed25519.pub"
}

variable "ocpus" {
  type    = number
  default = 2
}

variable "memory_gb" {
  type    = number
  default = 12
}

variable "disk_gb" {
  type    = number
  default = 200
}

variable "ad_index" {
  type    = number
  default = 0
}
