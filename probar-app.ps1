# Script PowerShell para probar la aplicacion en Windows

Write-Host "Probando la aplicacion Billetera..." -ForegroundColor Cyan
Write-Host ""

# 1. Verificar que el contenedor MariaDB esta corriendo
Write-Host "Paso 1: Verificando contenedor MariaDB..." -ForegroundColor Yellow
$mariadbRunning = docker ps --format "{{.Names}}" | Select-String -Pattern "my-mariadb-container"

if ($mariadbRunning) {
    Write-Host "[OK] Contenedor MariaDB esta corriendo" -ForegroundColor Green
} else {
    Write-Host "[ERROR] El contenedor my-mariadb-container no esta corriendo" -ForegroundColor Red
    Write-Host "   Por favor, inicia tu contenedor MariaDB primero" -ForegroundColor Red
    exit 1
}

# 2. Verificar que esta en la red
Write-Host ""
Write-Host "Paso 2: Verificando red doli-brik..." -ForegroundColor Yellow
$networkExists = docker network ls --format "{{.Name}}" | Select-String -Pattern "doli-brik"

if ($networkExists) {
    Write-Host "[OK] Red doli-brik existe" -ForegroundColor Green
    
    # Verificar si el contenedor esta en la red
    $networkInfo = docker network inspect doli-brik 2>$null
    if ($networkInfo -match "my-mariadb-container") {
        Write-Host "[OK] Contenedor MariaDB esta en la red doli-brik" -ForegroundColor Green
    } else {
        Write-Host "[INFO] Contenedor MariaDB no esta en la red. Conectandolo..." -ForegroundColor Yellow
        docker network connect doli-brik my-mariadb-container 2>$null
        Write-Host "[OK] Conectado a la red" -ForegroundColor Green
    }
} else {
    Write-Host "[INFO] Red doli-brik no existe. Creandola..." -ForegroundColor Yellow
    docker network create doli-brik 2>$null
    docker network connect doli-brik my-mariadb-container 2>$null
    Write-Host "[OK] Red creada y contenedor conectado" -ForegroundColor Green
}

# 3. Crear la base de datos si no existe
Write-Host ""
Write-Host "Paso 3: Verificando base de datos billetera..." -ForegroundColor Yellow
$dbCheck = docker exec my-mariadb-container mysql -u fer -p123 -e "SHOW DATABASES LIKE 'billetera';" 2>$null

if ($dbCheck -match "billetera") {
    Write-Host "[OK] Base de datos billetera ya existe" -ForegroundColor Green
} else {
    Write-Host "[INFO] Base de datos billetera no existe. Creandola..." -ForegroundColor Yellow
    docker exec my-mariadb-container mysql -u fer -p123 -e "CREATE DATABASE IF NOT EXISTS billetera CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;" 2>$null
    Write-Host "[OK] Base de datos creada" -ForegroundColor Green
}

# 4. Construir y ejecutar la aplicacion
Write-Host ""
Write-Host "Paso 4: Construyendo y ejecutando la aplicacion..." -ForegroundColor Yellow
Write-Host "   Esto puede tardar unos minutos la primera vez..." -ForegroundColor Gray
docker-compose up --build -d

# 5. Esperar a que la aplicacion inicie
Write-Host ""
Write-Host "Paso 5: Esperando a que la aplicacion inicie..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

# 6. Verificar que funciona
Write-Host ""
Write-Host "Paso 6: Verificando que la aplicacion funciona..." -ForegroundColor Yellow
$maxAttempts = 30
$attempt = 0
$success = $false

while ($attempt -lt $maxAttempts -and -not $success) {
    $attempt++
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8093/api/health" -TimeoutSec 2 -ErrorAction SilentlyContinue
        if ($response.StatusCode -eq 200) {
            Write-Host "[OK] Aplicacion funcionando correctamente!" -ForegroundColor Green
            Write-Host ""
            Write-Host "Puedes acceder a:" -ForegroundColor Cyan
            Write-Host "   - Vista web: http://localhost:8093" -ForegroundColor White
            Write-Host "   - API health: http://localhost:8093/api/health" -ForegroundColor White
            Write-Host ""
            Write-Host "Ver logs: docker-compose logs -f billetera-app" -ForegroundColor Gray
            $success = $true
            exit 0
        }
    } catch {
        Write-Host "   Esperando... ($attempt/$maxAttempts)" -ForegroundColor Gray
        Start-Sleep -Seconds 2
    }
}

if (-not $success) {
    Write-Host "[ERROR] La aplicacion no respondio despues de 60 segundos" -ForegroundColor Red
    Write-Host "   Revisa los logs con: docker-compose logs billetera-app" -ForegroundColor Yellow
    exit 1
}
