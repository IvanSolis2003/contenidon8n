param([int]$EsperaSegundos = 120)

Set-Location $PSScriptRoot
$zona = 0

while ($true) {
    $salida = terraform apply -auto-approve -input=false -no-color "-target=oci_core_instance.n8n" -var "ad_index=$zona" 2>&1 | Out-String
    if ($LASTEXITCODE -eq 0) { break }
    if ($salida -notmatch 'Out of host capacity|TooManyRequests|429-|50[0-9]-|timeout|dial tcp') {
        Write-Host $salida
        Write-Host "Error distinto a falta de cupo. Reintentos detenidos."
        exit 1
    }
    Write-Host "$(Get-Date -Format 'dd-MM HH:mm:ss') AD-$($zona + 1): sin cupo, reintento en $EsperaSegundos segundos"
    $zona = ($zona + 1) % 3
    Start-Sleep -Seconds $EsperaSegundos
}

Write-Host "Instancia creada. Asignando la IP fija..."
terraform apply -auto-approve -input=false -no-color
if ($LASTEXITCODE -ne 0) {
    Write-Host "La instancia existe, pero fallo la asignacion de la IP. Ejecutar: terraform apply"
    exit 1
}
[console]::Beep(1000, 800)
Write-Host "LISTO: https://contenidon8n.iasmtech.com estara disponible en unos 10 minutos."
