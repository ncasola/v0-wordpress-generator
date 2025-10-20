# 🐳 Docker Setup - WordPress Theme Generator

Este documento explica cómo configurar y ejecutar el proyecto usando Docker para testing antes de subirlo a producción.

## 📋 Prerrequisitos

- Docker Desktop instalado y ejecutándose
- Docker Compose v2.0+
- pnpm instalado globalmente (opcional, para desarrollo local)

## 🚀 Configuración Rápida

### 1. Clonar y configurar variables de entorno

```bash
# Clonar el repositorio
git clone <tu-repositorio>
cd v0-wordpress-generator

# Copiar archivo de ejemplo de variables de entorno
cp env.example .env

# Editar las variables de entorno necesarias
nano .env
```

### 2. Configurar variables de entorno

Edita el archivo `.env` con tus valores reales:

```env
# Base de datos Neon (obligatoria)
DATABASE_URL="postgresql://usuario:password@ep-xxx-xxx.us-east-1.aws.neon.tech/neondb?sslmode=require"

# Stack Auth (obligatorias para autenticación - variables públicas)
NEXT_PUBLIC_STACK_PROJECT_ID="tu-project-id"
NEXT_PUBLIC_STACK_CLIENT_KEY="tu-client-key"

# Encriptación (genera una clave segura)
ENCRYPTION_KEY="clave-super-segura-de-32-caracteres"
```

**Nota**: Las API Keys (OpenAI y V0) se configuran por usuario dentro de la aplicación, no son necesarias como variables de entorno globales.

### 3. Construir y ejecutar con Docker Compose

```bash
# Construir y ejecutar todos los servicios
docker-compose up --build

# O ejecutar en segundo plano
docker-compose up -d --build
```

## 🔧 Comandos Útiles

### Desarrollo y Testing

```bash
# Ver logs en tiempo real
docker-compose logs -f app

# Ver logs de todos los servicios
docker-compose logs -f

# Reiniciar solo la aplicación
docker-compose restart app

# Ejecutar comandos en el contenedor
docker-compose exec app sh

# Ejecutar migraciones de Prisma manualmente
docker-compose exec app npx prisma migrate deploy

# Generar cliente Prisma
docker-compose exec app npx prisma generate
```

### Base de Datos (Neon)

```bash
# Conectar a Neon DB usando tu DATABASE_URL
psql $DATABASE_URL

# Hacer backup de la base de datos
pg_dump $DATABASE_URL > backup.sql

# Restaurar backup
psql $DATABASE_URL < backup.sql
```

### Limpieza

```bash
# Detener todos los servicios
docker-compose down

# Detener y eliminar volúmenes (¡CUIDADO! Borra datos)
docker-compose down -v

# Eliminar imágenes construidas
docker-compose down --rmi all

# Limpiar todo (contenedores, imágenes, volúmenes)
docker system prune -a
```

## 🌐 Acceso a la Aplicación

Una vez ejecutando, puedes acceder a:

- **Aplicación**: http://localhost:3000
- **Redis**: localhost:6379
- **Base de datos**: Neon DB (usando DATABASE_URL)

## 🏗️ Arquitectura de Servicios

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Next.js App   │────│   Neon DB      │    │     Redis       │
│   (Puerto 3000) │    │   (Cloud)      │    │   (Puerto 6379) │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

### Servicios incluidos:

- **app**: Aplicación Next.js con Prisma
- **redis**: Cache Redis (opcional)
- **Neon DB**: Base de datos PostgreSQL en la nube

## 🔍 Troubleshooting

### Problemas comunes:

1. **Error de conexión a la base de datos**
   ```bash
   # Verificar que la DATABASE_URL esté correcta en .env
   echo $DATABASE_URL
   
   # Probar conexión a Neon
   psql $DATABASE_URL
   ```

2. **Error de migraciones de Prisma**
   ```bash
   # Ejecutar migraciones manualmente
   docker-compose exec app npx prisma migrate deploy
   
   # Resetear base de datos (¡CUIDADO!)
   docker-compose exec app npx prisma migrate reset
   ```

3. **Puerto ya en uso**
   ```bash
   # Cambiar puertos en docker-compose.yml
   ports:
     - "3001:3000"  # Cambiar puerto externo
   ```

4. **Problemas de permisos**
   ```bash
   # En Linux/Mac, ajustar permisos
   sudo chown -R $USER:$USER .
   ```

## 📦 Build para Producción

### Crear imagen optimizada:

```bash
# Build de la imagen
docker build -t wptheme-generator:latest .

# Ejecutar imagen construida
docker run -p 3000:3000 --env-file .env wptheme-generator:latest
```

### Push a registro:

```bash
# Tag para tu registro
docker tag wptheme-generator:latest tu-registro/wptheme-generator:latest

# Push
docker push tu-registro/wptheme-generator:latest
```

## 🔒 Consideraciones de Seguridad

1. **Nunca commits archivos `.env`** con claves reales
2. **Usa secretos de Docker** en producción
3. **Genera claves de encriptación seguras** para producción
4. **Configura firewall** para limitar acceso a puertos
5. **Usa HTTPS** en producción

## 📝 Notas Adicionales

- El script `docker-entrypoint.sh` maneja automáticamente las migraciones de Prisma
- Redis es opcional pero recomendado para caché
- La aplicación se ejecuta en modo `standalone` para optimizar el tamaño de la imagen
- La base de datos Neon se maneja externamente, no requiere contenedor local

## 🆘 Soporte

Si encuentras problemas:

1. Verifica los logs: `docker-compose logs -f`
2. Revisa las variables de entorno
3. Asegúrate de que todos los servicios estén saludables: `docker-compose ps`
4. Consulta la documentación de Docker y Next.js
