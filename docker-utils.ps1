# Script de utilidad para manejar Docker en WordPress Theme Generator (PowerShell)
# Uso: .\docker-utils.ps1 [comando]

param(
    [Parameter(Position=0)]
    [string]$Command = "help",
    [Parameter(Position=1)]
    [string]$BackupFile = ""
)

# Función para mostrar ayuda
function Show-Help {
    Write-Host "🐳 Docker Utils - WordPress Theme Generator" -ForegroundColor Blue
    Write-Host ""
    Write-Host "Comandos disponibles:"
    Write-Host "  start     - Iniciar todos los servicios" -ForegroundColor Green
    Write-Host "  stop      - Detener todos los servicios" -ForegroundColor Green
    Write-Host "  restart   - Reiniciar todos los servicios" -ForegroundColor Green
    Write-Host "  build     - Construir imágenes" -ForegroundColor Green
    Write-Host "  logs      - Ver logs de la aplicación" -ForegroundColor Green
    Write-Host "  shell     - Abrir shell en el contenedor de la app" -ForegroundColor Green
    Write-Host "  db        - Conectar a la base de datos" -ForegroundColor Green
    Write-Host "  migrate   - Ejecutar migraciones de Prisma" -ForegroundColor Green
    Write-Host "  clean     - Limpiar contenedores e imágenes" -ForegroundColor Green
    Write-Host "  status    - Ver estado de los servicios" -ForegroundColor Green
    Write-Host "  backup    - Hacer backup de la base de datos" -ForegroundColor Green
    Write-Host "  restore   - Restaurar backup de la base de datos" -ForegroundColor Green
    Write-Host ""
    Write-Host "Ejemplos:"
    Write-Host "  .\docker-utils.ps1 start"
    Write-Host "  .\docker-utils.ps1 logs"
    Write-Host "  .\docker-utils.ps1 db"
}

# Función para verificar si Docker está ejecutándose
function Test-Docker {
    try {
        docker info | Out-Null
        return $true
    }
    catch {
        Write-Host "❌ Docker no está ejecutándose. Por favor inicia Docker Desktop." -ForegroundColor Red
        exit 1
    }
}

# Función para verificar si existe el archivo .env
function Test-EnvFile {
    if (-not (Test-Path ".env")) {
        Write-Host "⚠️  Archivo .env no encontrado. Copiando desde env.example..." -ForegroundColor Yellow
        if (Test-Path "env.example") {
            Copy-Item "env.example" ".env"
            Write-Host "✅ Archivo .env creado. Por favor edita las variables necesarias." -ForegroundColor Green
        }
        else {
            Write-Host "❌ Archivo env.example no encontrado." -ForegroundColor Red
            exit 1
        }
    }
}

# Función para iniciar servicios
function Start-Services {
    Write-Host "🚀 Iniciando servicios..." -ForegroundColor Blue
    docker-compose up -d --build
    Write-Host "✅ Servicios iniciados" -ForegroundColor Green
    Write-Host "📱 Aplicación disponible en: http://localhost:3000" -ForegroundColor Yellow
}

# Función para detener servicios
function Stop-Services {
    Write-Host "🛑 Deteniendo servicios..." -ForegroundColor Blue
    docker-compose down
    Write-Host "✅ Servicios detenidos" -ForegroundColor Green
}

# Función para reiniciar servicios
function Restart-Services {
    Write-Host "🔄 Reiniciando servicios..." -ForegroundColor Blue
    docker-compose restart
    Write-Host "✅ Servicios reiniciados" -ForegroundColor Green
}

# Función para construir imágenes
function Build-Images {
    Write-Host "🏗️  Construyendo imágenes..." -ForegroundColor Blue
    docker-compose build --no-cache
    Write-Host "✅ Imágenes construidas" -ForegroundColor Green
}

# Función para ver logs
function Show-Logs {
    Write-Host "📋 Mostrando logs de la aplicación..." -ForegroundColor Blue
    docker-compose logs -f app
}

# Función para abrir shell
function Open-Shell {
    Write-Host "🐚 Abriendo shell en el contenedor de la aplicación..." -ForegroundColor Blue
    docker-compose exec app sh
}

# Función para conectar a la base de datos (Neon)
function Connect-Database {
    Write-Host "🗄️  Para conectar a Neon DB, usa tu cliente PostgreSQL favorito con la DATABASE_URL del .env" -ForegroundColor Blue
    Write-Host "Ejemplo: psql \$env:DATABASE_URL" -ForegroundColor Yellow
}

# Función para ejecutar migraciones
function Run-Migrations {
    Write-Host "🔄 Ejecutando migraciones de Prisma..." -ForegroundColor Blue
    docker-compose exec app npx prisma migrate deploy
    Write-Host "✅ Migraciones ejecutadas" -ForegroundColor Green
}

# Función para limpiar
function Clean-Docker {
    Write-Host "🧹 Limpiando contenedores e imágenes..." -ForegroundColor Yellow
    docker-compose down --rmi all --volumes --remove-orphans
    docker system prune -f
    Write-Host "✅ Limpieza completada" -ForegroundColor Green
}

# Función para ver estado
function Show-Status {
    Write-Host "📊 Estado de los servicios:" -ForegroundColor Blue
    docker-compose ps
}

# Función para hacer backup (Neon)
function Backup-Database {
    Write-Host "💾 Para hacer backup de Neon DB, usa pg_dump con tu DATABASE_URL" -ForegroundColor Blue
    Write-Host "Ejemplo: pg_dump \$env:DATABASE_URL > backup.sql" -ForegroundColor Yellow
}

# Función para restaurar backup (Neon)
function Restore-Database {
    Write-Host "🔄 Para restaurar backup en Neon DB, usa psql con tu DATABASE_URL" -ForegroundColor Blue
    Write-Host "Ejemplo: psql \$env:DATABASE_URL < backup.sql" -ForegroundColor Yellow
}

# Verificaciones iniciales
Test-Docker
Test-EnvFile

# Manejo de comandos
switch ($Command.ToLower()) {
    "start" {
        Start-Services
    }
    "stop" {
        Stop-Services
    }
    "restart" {
        Restart-Services
    }
    "build" {
        Build-Images
    }
    "logs" {
        Show-Logs
    }
    "shell" {
        Open-Shell
    }
    "db" {
        Connect-Database
    }
    "migrate" {
        Run-Migrations
    }
    "clean" {
        Clean-Docker
    }
    "status" {
        Show-Status
    }
    "backup" {
        Backup-Database
    }
    "restore" {
        Restore-Database
    }
    default {
        Show-Help
    }
}
