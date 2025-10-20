# Dockerfile para WordPress Theme Generator
FROM node:22-alpine AS base
# Variables públicas de Stack Auth (configurar en build)
ARG STACK_PROJECT_ID
ARG STACK_PUBLISHABLE_CLIENT_KEY
ARG DATABASE_URL
ARG ENCRYPTION_KEY
ARG NODE_ENV
ARG STACK_SECRET_SERVER_KEY
ENV NEXT_PUBLIC_STACK_PROJECT_ID=$STACK_PROJECT_ID
ENV NEXT_PUBLIC_STACK_PUBLISHABLE_CLIENT_KEY=$STACK_PUBLISHABLE_CLIENT_KEY
ENV DATABASE_URL=$DATABASE_URL
ENV ENCRYPTION_KEY=$ENCRYPTION_KEY
ENV NODE_ENV=$NODE_ENV
ENV STACK_SECRET_SERVER_KEY=$STACK_SECRET_SERVER_KEY
# Instalar pnpm globalmente
RUN npm install -g pnpm

# Instalar dependencias solo cuando sea necesario
FROM base AS deps
WORKDIR /app

# Copiar archivos de dependencias
COPY package.json pnpm-lock.yaml ./
# Copiar esquema de Prisma primero
COPY prisma ./prisma
RUN pnpm install --frozen-lockfile

# Rebuild del código fuente solo cuando sea necesario
FROM base AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules

# Copiar el resto del código
COPY . .

# Build de la aplicación
RUN pnpm build

# Imagen de producción, copiar todos los archivos y ejecutar next
FROM base AS runner
WORKDIR /app

ENV NODE_ENV=production
# Deshabilitar telemetría de Next.js
ENV NEXT_TELEMETRY_DISABLED=1

RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

# Crear directorio .next con permisos correctos
RUN mkdir .next
RUN chown nextjs:nodejs .next

# Copiar archivos de build
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static

USER nextjs

EXPOSE 3000

ENV PORT=3000
ENV HOSTNAME="0.0.0.0"

# Script de inicio que ejecuta migraciones y luego la app
COPY --chown=nextjs:nodejs docker-entrypoint.sh ./
RUN chmod +x docker-entrypoint.sh

CMD ["./docker-entrypoint.sh"]
