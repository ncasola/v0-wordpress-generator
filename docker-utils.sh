#!/bin/bash

# Script de utilidad para manejar Docker en WordPress Theme Generator
# Uso: ./docker-utils.sh [comando]

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Función para mostrar ayuda
show_help() {
    echo -e "${BLUE}🐳 Docker Utils - WordPress Theme Generator${NC}"
    echo ""
    echo "Comandos disponibles:"
    echo "  ${GREEN}start${NC}     - Iniciar todos los servicios"
    echo "  ${GREEN}stop${NC}      - Detener todos los servicios"
    echo "  ${GREEN}restart${NC}   - Reiniciar todos los servicios"
    echo "  ${GREEN}build${NC}     - Construir imágenes"
    echo "  ${GREEN}logs${NC}      - Ver logs de la aplicación"
    echo "  ${GREEN}shell${NC}     - Abrir shell en el contenedor de la app"
    echo "  ${GREEN}db${NC}        - Conectar a la base de datos"
    echo "  ${GREEN}migrate${NC}   - Ejecutar migraciones de Prisma"
    echo "  ${GREEN}clean${NC}     - Limpiar contenedores e imágenes"
    echo "  ${GREEN}status${NC}    - Ver estado de los servicios"
    echo "  ${GREEN}backup${NC}    - Hacer backup de la base de datos"
    echo "  ${GREEN}restore${NC}   - Restaurar backup de la base de datos"
    echo ""
    echo "Ejemplos:"
    echo "  ./docker-utils.sh start"
    echo "  ./docker-utils.sh logs"
    echo "  ./docker-utils.sh db"
}

# Función para verificar si Docker está ejecutándose
check_docker() {
    if ! docker info > /dev/null 2>&1; then
        echo -e "${RED}❌ Docker no está ejecutándose. Por favor inicia Docker Desktop.${NC}"
        exit 1
    fi
}

# Función para verificar si existe el archivo .env
check_env() {
    if [ ! -f .env ]; then
        echo -e "${YELLOW}⚠️  Archivo .env no encontrado. Copiando desde env.example...${NC}"
        if [ -f env.example ]; then
            cp env.example .env
            echo -e "${GREEN}✅ Archivo .env creado. Por favor edita las variables necesarias.${NC}"
        else
            echo -e "${RED}❌ Archivo env.example no encontrado.${NC}"
            exit 1
        fi
    fi
}

# Función para iniciar servicios
start_services() {
    echo -e "${BLUE}🚀 Iniciando servicios...${NC}"
    docker-compose up -d --build
    echo -e "${GREEN}✅ Servicios iniciados${NC}"
    echo -e "${YELLOW}📱 Aplicación disponible en: http://localhost:3000${NC}"
}

# Función para detener servicios
stop_services() {
    echo -e "${BLUE}🛑 Deteniendo servicios...${NC}"
    docker-compose down
    echo -e "${GREEN}✅ Servicios detenidos${NC}"
}

# Función para reiniciar servicios
restart_services() {
    echo -e "${BLUE}🔄 Reiniciando servicios...${NC}"
    docker-compose restart
    echo -e "${GREEN}✅ Servicios reiniciados${NC}"
}

# Función para construir imágenes
build_images() {
    echo -e "${BLUE}🏗️  Construyendo imágenes...${NC}"
    docker-compose build --no-cache
    echo -e "${GREEN}✅ Imágenes construidas${NC}"
}

# Función para ver logs
show_logs() {
    echo -e "${BLUE}📋 Mostrando logs de la aplicación...${NC}"
    docker-compose logs -f app
}

# Función para abrir shell
open_shell() {
    echo -e "${BLUE}🐚 Abriendo shell en el contenedor de la aplicación...${NC}"
    docker-compose exec app sh
}

# Función para conectar a la base de datos (Neon)
connect_db() {
    echo -e "${BLUE}🗄️  Para conectar a Neon DB, usa tu cliente PostgreSQL favorito con la DATABASE_URL del .env${NC}"
    echo -e "${YELLOW}Ejemplo: psql \$DATABASE_URL${NC}"
}

# Función para ejecutar migraciones
run_migrations() {
    echo -e "${BLUE}🔄 Ejecutando migraciones de Prisma...${NC}"
    docker-compose exec app npx prisma migrate deploy
    echo -e "${GREEN}✅ Migraciones ejecutadas${NC}"
}

# Función para limpiar
clean_docker() {
    echo -e "${YELLOW}🧹 Limpiando contenedores e imágenes...${NC}"
    docker-compose down --rmi all --volumes --remove-orphans
    docker system prune -f
    echo -e "${GREEN}✅ Limpieza completada${NC}"
}

# Función para ver estado
show_status() {
    echo -e "${BLUE}📊 Estado de los servicios:${NC}"
    docker-compose ps
}

# Función para hacer backup (Neon)
backup_db() {
    echo -e "${BLUE}💾 Para hacer backup de Neon DB, usa pg_dump con tu DATABASE_URL${NC}"
    echo -e "${YELLOW}Ejemplo: pg_dump \$DATABASE_URL > backup.sql${NC}"
}

# Función para restaurar backup (Neon)
restore_db() {
    echo -e "${BLUE}🔄 Para restaurar backup en Neon DB, usa psql con tu DATABASE_URL${NC}"
    echo -e "${YELLOW}Ejemplo: psql \$DATABASE_URL < backup.sql${NC}"
}

# Verificaciones iniciales
check_docker
check_env

# Manejo de comandos
case "${1:-help}" in
    "start")
        start_services
        ;;
    "stop")
        stop_services
        ;;
    "restart")
        restart_services
        ;;
    "build")
        build_images
        ;;
    "logs")
        show_logs
        ;;
    "shell")
        open_shell
        ;;
    "db")
        connect_db
        ;;
    "migrate")
        run_migrations
        ;;
    "clean")
        clean_docker
        ;;
    "status")
        show_status
        ;;
    "backup")
        backup_db
        ;;
    "restore")
        restore_db "$@"
        ;;
    "help"|*)
        show_help
        ;;
esac
