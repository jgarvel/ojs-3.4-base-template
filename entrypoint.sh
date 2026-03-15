#!/bin/sh
set -e

# =========================================================================
# Entrypoint Dinámico para Contenedor OJS 3.4
# Asegura la existencia de directorios requeridos y fija permisos correctos
# =========================================================================

echo "[OJS Init] Verificando e inicializando estructura de directorios de OJS..."

# Crear subdirectorios de cache principales requeridos por OJS
mkdir -p \
  /var/www/html/cache/opcache \
  /var/www/html/cache/_db \
  /var/www/html/cache/fc-locale \
  /var/www/html/cache/fc-lists \
  /var/www/html/cache/fc-plugins \
  /var/www/html/public \
  /var/www/files

echo "[OJS Init] Ajustando propietario a www-data (Apache)..."
chown -R www-data:www-data \
  /var/www/html/cache \
  /var/www/html/public \
  /var/www/files

echo "[OJS Init] Configurando permisos 755 de escritura/lectura..."
chmod -R 755 \
  /var/www/html/cache \
  /var/www/html/public \
  /var/www/files

echo "[OJS Init] Iniciando proceso principal de Apache2..."
# Redirigir el control a apache para que quede en foreground
exec apache2-foreground
