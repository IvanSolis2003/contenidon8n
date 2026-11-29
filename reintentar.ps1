param([int]$EsperaSegundos = 60)

Set-Location $PSScriptRoot
$tamanos = @(
    @{ ocpus = 2; memoria = 12 },
    @{ ocpus = 1; memoria = 12 },
    @{ ocpus = 2; memoria = 8 },
    @{ ocpus = 1; memoria = 8 },
    @{ ocpus = 1; memoria = 6 }
)
$intento = 0

while ($true) {
    $zona = $intento % 3
    $tamano = $tamanos[[math]::Floor($intento / 3) % $tamanos.Count]
    $salida = terraform apply -auto-approve -input=false -no-color "-target=oci_core_instance.n8n" -var "ad_index=$zona" -var "ocpus=$($tamano.ocpus)" -var "memory_gb=$($tamano.memoria)" 2>&1 | Out-String
    if ($LASTEXITCODE -eq 0) { break }
    if ($salida -notmatch 'Out of host capacity|TooManyRequests|429-|50[0-9]-|timeout|dial tcp') {
        Write-Host $salida
        Write-Host "Error distinto a falta de cupo. Reintentos detenidos."
        exit 1
    }
    Write-Host "$(Get-Date -Format 'dd-MM HH:mm:ss') AD-$($zona + 1) $($tamano.ocpus) OCPU $($tamano.memoria) GB: sin cupo, reintento en $EsperaSegundos segundos"
    $intento++
    Start-Sleep -Seconds $EsperaSegundos
}

Set-Content -Path tamano.auto.tfvars -Encoding ascii -Value "ocpus = $($tamano.ocpus)", "memory_gb = $($tamano.memoria)"
Write-Host "Instancia creada con $($tamano.ocpus) OCPU y $($tamano.memoria) GB. Asignando la IP fija..."
terraform apply -auto-approve -input=false -no-color
if ($LASTEXITCODE -ne 0) {
    Write-Host "La instancia existe, pero fallo la asignacion de la IP. Ejecutar: terraform apply"
    exit 1
}
[console]::Beep(1000, 800)
Write-Host "LISTO: https://contenidon8n.iasmtech.com estara disponible en unos 10 minutos."
