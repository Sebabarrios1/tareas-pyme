# =====================================================================
# Versión Windows (PowerShell) del script de evidencia.
# Uso, desde la carpeta del repo:
#     Copy-Item .env.example .env
#     powershell -ExecutionPolicy Bypass -File .\scripts\evidencia.ps1
# =====================================================================
$ErrorActionPreference = "Continue"
Set-Location (Join-Path $PSScriptRoot "..")

if (-not (Test-Path ".env")) { Write-Host "Falta .env -> Copy-Item .env.example .env"; exit 1 }

# Leer el puerto de la web desde .env
$webPort = "8080"; $adminerPort = "8081"
Get-Content .env | ForEach-Object {
    if ($_ -match '^\s*WEB_PORT\s*=\s*(\d+)') { $webPort = $Matches[1] }
    if ($_ -match '^\s*ADMINER_PORT\s*=\s*(\d+)') { $adminerPort = $Matches[1] }
}
$base = "http://localhost:$webPort/api"

New-Item -ItemType Directory -Force evidencia | Out-Null
$salida = "evidencia/evidencia-$env:COMPUTERNAME-$(Get-Date -Format 'yyyyMMdd-HHmmss').txt"
Start-Transcript -Path $salida | Out-Null

function Titulo($t) { Write-Host "`n==================== $t ====================" }

Titulo "EQUIPO"
Write-Host "Fecha:   $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
Write-Host "Host:    $env:COMPUTERNAME"
Write-Host "Usuario: $env:USERNAME"
Write-Host "SO:      $((Get-CimInstance Win32_OperatingSystem).Caption)"

Titulo "VERSIONES"
docker --version
docker compose version

Titulo "ORIGEN DEL CODIGO (GitHub)"
git remote get-url origin
git log -1 --format="Commit: %h  %s  (%ci)"

Titulo "DESPLIEGUE: docker compose up -d --build --wait"
docker compose up -d --build --wait

Titulo "SERVICIOS"
docker compose ps

Titulo "REDES Y VOLUMEN"
docker network ls --filter name=tareas-pyme
docker volume ls --filter name=tareas-pyme

Titulo "SALUD DE LA API"
Invoke-RestMethod "$base/health" | ConvertTo-Json

Titulo "PRUEBA DE ENDPOINTS"
$nueva = Invoke-RestMethod -Method Post "$base/tareas" -ContentType "application/json" `
         -Body '{"titulo":"Tarea de prueba","responsable":"evidencia-ps"}'
Write-Host "POST /tareas -> id $($nueva.id), estado $($nueva.estado)"
$mov = Invoke-RestMethod -Method Patch "$base/tareas/$($nueva.id)/estado" -ContentType "application/json" `
       -Body '{"estado":"Done"}'
Write-Host "PATCH estado -> $($mov.estado)"
Invoke-RestMethod -Method Delete "$base/tareas/$($nueva.id)" | Out-Null
Write-Host "DELETE /tareas/$($nueva.id) -> OK"

Titulo "PRUEBA DE PERSISTENCIA"
$marca = "persistencia-$env:COMPUTERNAME-$([DateTimeOffset]::Now.ToUnixTimeSeconds())"
Invoke-RestMethod -Method Post "$base/tareas" -ContentType "application/json" `
    -Body "{`"titulo`":`"$marca`",`"responsable`":`"evidencia`"}" | ConvertTo-Json
Write-Host "-> docker compose down   (se eliminan los contenedores, NO el volumen)"
docker compose down
Write-Host "-> docker compose up -d --wait"
docker compose up -d --wait
$tareas = Invoke-RestMethod "$base/tareas"
if ($tareas.titulo -contains $marca) {
    Write-Host "OK: la tarea '$marca' sigue en la base despues de recrear los contenedores."
} else {
    Write-Host "ERROR: la tarea no se encontro despues del reinicio."
}

Titulo "REPORTE"
Invoke-RestMethod "$base/reportes/resumen" | ConvertTo-Json -Depth 4

Titulo "FIN"
Write-Host "Evidencia guardada en $salida"
Write-Host "Saca ademas capturas de http://localhost:$webPort y http://localhost:$adminerPort"
Stop-Transcript | Out-Null
