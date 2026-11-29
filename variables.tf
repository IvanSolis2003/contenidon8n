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
