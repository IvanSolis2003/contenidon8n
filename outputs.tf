output "public_ip" {
  value = oci_core_public_ip.n8n.ip_address
}

output "ssh" {
  value = "ssh ubuntu@${oci_core_public_ip.n8n.ip_address}"
}

output "n8n_encryption_key" {
  value     = random_password.n8n_encryption_key.result
  sensitive = true
}
