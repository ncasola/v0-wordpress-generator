#!/bin/sh

# Script de entrada para Docker

set -e

echo "🚀 Iniciando WordPress Theme Generator..."

# Iniciar la aplicación Next.js
echo "🎯 Iniciando aplicación Next.js..."
exec node server.js
