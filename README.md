# n8n en Oracle Cloud (Always Free, Ashburn) con Terraform

Infraestructura de `contenidon8n.iasmtech.com` en una cuenta propia de Oracle Cloud, región `us-ashburn-1`.

| Recurso | Valor |
|---|---|
| Shape | `VM.Standard.A1.Flex` |
| CPU y memoria | 2 OCPU y 12 GB |
| Disco de arranque | 200 GB |
| Sistema | Ubuntu 24.04 ARM |
| Stack | n8n 2.49.8 + Postgres 16 + Caddy |

## Requisitos

- Terraform 1.5 o superior
- Perfil `ASHBURN` en `~/.oci/config`
- Llave SSH pública (`~/.ssh/id_ed25519.pub`)

## Uso

1. Crear `terraform.tfvars` (no se sube a Git):

   ```hcl
   compartment_ocid = "<OCID del tenancy>"
   my_ip_cidr       = "<tu IP pública>/32"
   domain           = "contenidon8n.iasmtech.com"
   ```

2. Ejecutar:

   ```powershell
   terraform init
   terraform plan -out=tfplan
   terraform apply tfplan
   ```

3. Crear el registro A del dominio hacia el output `public_ip`.

## Si Oracle responde `Out of host capacity`

Ejecutar desde PowerShell y dejar la ventana abierta:

```powershell
.\reintentar.ps1
```

- Prueba en las 3 zonas de disponibilidad estos tamaños, de mayor a menor: 2/12, 1/12, 2/8, 1/8 y 1/6 (OCPU/GB), y repite.
- Espera 60 segundos entre intentos (`-EsperaSegundos` lo cambia).
- Crea el primer tamaño que Oracle acepte y lo guarda en `tamano.auto.tfvars`, para que un `apply` posterior no lo cambie.
- Al crear la instancia le asigna la IP reservada, suena un aviso y termina.
- Se detiene si aparece un error distinto a falta de cupo.
- El PC debe estar encendido y sin suspenderse. Para detenerlo, cerrar la ventana.

## Reintento desde AWS

La Lambda del repo `oci-a1-retry` (workspace `ashburn`) hace el mismo reintento sin depender del PC y avisa por correo. No usar a la vez que `reintentar.ps1`.

1. Generar el `cloud-init` desde Git Bash:

   ```bash
   mkdir -p secretos
   terraform apply -refresh-only
   terraform output -raw user_data > secretos/user-data.yaml
   ```

2. Crear `reintento.tfvars` (no se sube a Git) y desplegar según el README de `oci-a1-retry`.
3. Cuando llegue el correo, importar la instancia antes de volver a aplicar, o se intentará crear otra:

   ```powershell
   terraform import oci_core_instance.n8n <OCID de la instancia>
   ```

4. Guardar en `tamano.auto.tfvars` el `ocpus` y `memory_gb` que indica el correo y revisar `terraform plan`: no debe reemplazar la VM ni la IP.

## Después de crearse la VM

1. Esperar de 5 a 10 minutos y abrir `https://contenidon8n.iasmtech.com`.
2. Crear de inmediato la cuenta de propietario de n8n.
3. Guardar la clave de cifrado en un gestor de contraseñas: `terraform output -raw n8n_encryption_key`.

## Notas

- La regla SSH solo permite `my_ip_cidr`. Si cambia la IP, actualizarla y ejecutar `terraform apply -target=oci_core_security_list.n8n`.
- `cloud-init`, la imagen y la zona están protegidos con `ignore_changes`: cambiarlos no recrea la VM.
- La IP reservada tiene `prevent_destroy`, porque el dominio apunta a ella.
- Respaldo diario de Postgres a las 03:00 en `/opt/n8n/backups` (7 días de retención).
- Oracle puede recuperar una instancia Always Free inactiva: CPU, red y memoria bajo el 20 % durante 7 días.
- Los 200 GB son todo el almacenamiento gratuito de la cuenta: no queda espacio para otra VM sin costo.
- `terraform.tfstate`, `*.tfvars`, `secretos/` y `tfplan` contienen secretos y no deben subirse a Git.
