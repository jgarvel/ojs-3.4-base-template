# Plantilla Base Genérica para Despliegue de OJS 3.4 en Docker

Esta plantilla reutiliza toda la configuración validada en Fedora (con SELinux) para desplegar cualquier instalación de Open Journal Systems 3.4 mediante contenedores Docker.

## 🛠 Pre-requisitos
1. Docker y Docker Compose instalados (versión 2 de Compose).
2. Los archivos fuente de OJS 3.4 extraídos.
3. El archivo dump de tu base de datos (opcional si la base ya existe, pero preferible para inicializar un clon).
4. El directorio de archivos del host (`files`), donde OJS guarda todo lo que sus usuarios suben, que **debe** ir fuera del acceso público web.

## 🚀 Pasos para Iniciar un Proyecto

### 1. Clonar esta plantilla y renombrarla
Copia esta carpeta al directorio final de tu servidor web, por ejemplo: `cp -r ojs-3.4-base-template /home/admin/revista_historia` y ve a ese directorio.

### 2. Configurar Variables de Entorno (.env)
Este es el archivo principal que debes modificar para cada nuevo proyecto.
```bash
cp .env.example .env
nano .env
```
Rellena:
- `PROJECT_NAME`: Nombre ufológico, ej. `revista_historia`
- `MYSQL_DATABASE`, `MYSQL_USER`, `MYSQL_PASSWORD`, `MYSQL_ROOT_PASSWORD`
- `HOST_FILES_DIR`: Ruta **absoluta** a la carpeta privada de archivos fuera del contenedor. ¡Créala antes! (ej. `mkdir -p /home/admin/revista_historia/files`).

### 3. Colocar Archivos Públicos (OJS)
Descarga OJS 3.4 y coloca **todo su contenido** (directorios como `cache`, `classes`, `lib`, y archivos como `index.php`) dentro del directorio `./public_html/`.

Si ya tenías un `config.inc.php`, colócalo dentro de `./public_html/` y asegúrate de configurar la sección Database con las variables de Docker (host será `db` internamente):
```ini
[database]
driver = mysqli
host = db
username = ojs_db_user     # <--- Igual a .env (MYSQL_USER)
password = ojs_db_password # <--- Igual a .env (MYSQL_PASSWORD)
name = ojs_db              # <--- Igual a .env (MYSQL_DATABASE)
```

### 4. Importar Base de Datos Inicial (Si traes un Dump)
Coloca tu archivo `.sql` inicial (ejemplo: `mi_respaldo.sql`) en el mismo directorio principal. Luego edita el archivo `docker-compose.yml` local del proyecto y **descomenta**:
```yaml
      - ./mi_respaldo.sql:/docker-entrypoint-initdb.d/import.sql:ro
```
MariaDB importará automáticamente los datos a la base configurada en `.env` al arrancar el contenedor por primera vez (¡cuidado, si el volumen de BD ya existe, no se volverá a importar!).

### 5. Encender los Contenedores
Dado que hemos configurado permisos dinámicos y flags `:z` que manejan los contextos de SELinux (específicos en Fedora/CentOS/RHEL), podemos usar una simple orden:

```bash
docker compose up -d --build
```

El script de Bash `entrypoint.sh` se encargará de crear y ajustar los permisos (chmod 755 / chown www-data) de las carpetas de subida (`files`, `cache`, y `public`) según inicie OJS.

## 🌐 Configuración Adicional de Proxies y SSL
La carpeta `./nginx/conf/ojs.conf` ya incorpora un proxy reverso básico.
Si deseas exponer esto bajo Internet globalmente con SSL (HTTPS):
1. Coloca tus certificados en la carpeta `./nginx/ssl/`
2. Modifica `./nginx/conf/ojs.conf` para habilitar el bloque 443 
3. Reinicia Nginx con `docker compose restart nginx`.
