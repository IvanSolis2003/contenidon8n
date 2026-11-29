data "oci_identity_availability_domains" "ads" {
  compartment_id = var.compartment_ocid
}

data "oci_core_images" "ubuntu" {
  compartment_id           = var.compartment_ocid
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "24.04"
  shape                    = "VM.Standard.A1.Flex"
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

resource "random_password" "postgres" {
  length  = 32
  special = false
}

resource "random_password" "n8n_encryption_key" {
  length  = 32
  special = false
}

resource "oci_core_public_ip" "n8n" {
  compartment_id = var.compartment_ocid
  display_name   = "n8n-ip"
  lifetime       = "RESERVED"

  lifecycle {
    ignore_changes = [private_ip_id]
  }
}
