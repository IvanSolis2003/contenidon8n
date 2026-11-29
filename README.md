# n8n en Oracle Cloud (Always Free, Ashburn) con Terraform

Infraestructura de `contenidon8n.iasmtech.com` en una cuenta propia de Oracle Cloud, región `us-ashburn-1`.

| Recurso | Valor |
|---|---|
| Shape | `VM.Standard.A1.Flex` |
| CPU y memoria | 2 OCPU y 12 GB |
| Disco de arranque | 200 GB |
| Sistema | Ubuntu 24.04 ARM |
| Stack | n8n 2.49.8 + Postgres 16 + Caddy |

## Cómo se reparte el trabajo

- **Este repo (Terraform):** red, IP pública reservada, contraseñas y el `cloud-init`.
- **`oci-a1-retry` (Lambda en AWS, workspace `ashburn`):** reintenta crear la VM cada 5 minutos, alterna las zonas de disponibilidad, le asigna la IP reservada, avisa por correo y se detiene.

La VM no está en el state de este repo.

## Requisitos

- Terraform 1.5 o superior
- Perfil `ASHBURN` en `~/.oci/config`

## Uso

1. Crear `terraform.tfvars` (no se sube a Git):

   ```hcl
   compartment_ocid = "<OCID del tenancy>"
   my_ip_cidr       = "<tu IP pública>/32"
   domain           = "contenidon8n.iasmtech.com"
   ```

2. Crear la red y la IP:

   ```powershell
   terraform init
   terraform plan -out=tfplan
   terraform apply tfplan
   ```

3. Crear el registro A del dominio hacia el output `public_ip`.

4. Generar el `cloud-init` para la Lambda, desde Git Bash:

   ```bash
   mkdir -p secretos
   terraform output -raw user_data > secretos/user-data.yaml
   ```

5. Crear `reintento.tfvars` (no se sube a Git) con los datos OCI del perfil `ASHBURN`, los outputs `oci_*`, la ruta de `secretos/user-data.yaml`, el correo de avisos, `ocpus = 2`, `memory_gb = 12` y `disk_gb = 200`.

6. En el repo `oci-a1-retry`:

   ```powershell
   terraform workspace new ashburn
   terraform plan -var-file="../n8n-ashburn/reintento.tfvars" -out=tfplan-ashburn
   terraform apply tfplan-ashburn
   terraform workspace select default
   ```

7. Confirmar la suscripción de SNS desde el correo.

## Después de crearse la VM

1. Esperar de 5 a 10 minutos y abrir `https://contenidon8n.iasmtech.com`.
2. Crear de inmediato la cuenta de propietario de n8n.
3. Guardar la clave de cifrado en un gestor de contraseñas: `terraform output -raw n8n_encryption_key`.

## Notas

- La regla SSH solo permite `my_ip_cidr`. Si cambia la IP, actualizarla y ejecutar `terraform apply`.
- Respaldo diario de Postgres a las 03:00 en `/opt/n8n/backups` (7 días de retención).
- Oracle puede recuperar una instancia Always Free inactiva: CPU, red y memoria bajo el 20 % durante 7 días.
- Los 200 GB son todo el almacenamiento gratuito de la cuenta: no queda espacio para otra VM sin costo.
- `terraform.tfstate`, `*.tfvars` y `secretos/` contienen secretos y no deben subirse a Git.
