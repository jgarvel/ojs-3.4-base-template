FROM php:8.2-apache

# -----------------------------------------------------------------------------
# 1. Dependencias del sistema necesarias para instalar las extensiones de PHP
# -----------------------------------------------------------------------------
RUN apt-get update && apt-get install -y \
    libicu-dev \
    libzip-dev \
    libpng-dev \
    libjpeg62-turbo-dev \
    libfreetype6-dev \
    libonig-dev \
    && rm -rf /var/lib/apt/lists/*

# -----------------------------------------------------------------------------
# 2. Configurar la extensión GD (requerida por OJS para manipulación de imágenes)
# -----------------------------------------------------------------------------
RUN docker-php-ext-configure gd --with-freetype --with-jpeg

# -----------------------------------------------------------------------------
# 3. Instalar extensiones PHP no precompiladas en php:8.2-apache
#    (Nota: curl, json y xml ya vienen preinstaladas en la imagen base)
# -----------------------------------------------------------------------------
RUN docker-php-ext-install \
    mysqli \
    pdo_mysql \
    intl \
    mbstring \
    zip \
    gd \
    exif \
    bcmath \
    ftp

# -----------------------------------------------------------------------------
# 4. Habilitar Módulos de Apache (Rewrite y Headers)
# -----------------------------------------------------------------------------
RUN a2enmod rewrite headers

# Permitir el uso de archivos .htaccess en el directorio web (/var/www/html)
# Esto es crítico para el ruteo de OJS (REST API)
RUN sed -i 's/AllowOverride None/AllowOverride All/g' /etc/apache2/apache2.conf

# -----------------------------------------------------------------------------
# 5. Entrypoint (Ajuste de permisos en tiempo de ejecución)
# -----------------------------------------------------------------------------
# Copiamos un script que verifica y corrige los permisos para el usuario www-data
# Esto es esencial al usar volúmenes montados desde el host
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

# Establecemos el entrypoint modificado
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
