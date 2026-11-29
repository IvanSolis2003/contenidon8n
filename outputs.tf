output "public_ip" {
  value = oci_core_public_ip.n8n.ip_address
}

output "ssh" {
  value = "ssh ubuntu@${oci_core_public_ip.n8n.ip_address}"
}

output "oci_public_ip_ocid" {
  value = oci_core_public_ip.n8n.id
}

output "oci_subnet_ocid" {
  value = oci_core_subnet.public.id
}

output "oci_image_ocid" {
  value = data.oci_core_images.ubuntu.images[0].id
}

output "oci_availability_domain" {
  value = join(",", data.oci_identity_availability_domains.ads.availability_domains[*].name)
}

output "n8n_encryption_key" {
  value     = random_password.n8n_encryption_key.result
  sensitive = true
}

output "user_data" {
  sensitive = true
  value = templatefile("${path.module}/cloud-init.yaml.tftpl", {
    domain             = var.domain
    n8n_version        = var.n8n_version
    n8n_encryption_key = random_password.n8n_encryption_key.result
    postgres_password  = random_password.postgres.result
  })
}
