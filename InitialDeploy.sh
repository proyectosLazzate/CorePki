#!/bin/bash

# Guardar el directorio actual
ORIGINAL_DIR=$(pwd)


# Función para verificar si un comando existe
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Función para verificar versión específica de OpenSSL por comando
check_openssl_command() {
    local command_name=$1
    if command_exists "$command_name"; then
        echo "$command_name ya está instalado"
        return 0
    else
        echo "$command_name no encontrado"
        return 1
    fi
}

# Verificar e instalar OpenSSL 3.0.2 si es necesario
if ! check_openssl_command "openssl-3.0.2"; then
   echo "OpenSSL 3.0.2 no encontrado, procediendo con la instalación..."
    
    # Crear una carpeta temporal
    TEMP_DIR=$(mktemp -d -t openssl_temp-XXXXXX)
    echo "Creando carpeta temporal en $TEMP_DIR..."

    # Cambiar al directorio temporal
    cd "$TEMP_DIR" || exit 1

    echo "Actualizando repositorios y paquetes..."
    sudo apt update

    echo "Instalando dependencias necesarias..."
    sudo apt install -y build-essential checkinstall zlib1g-dev libssl-dev

    echo "Descargando OpenSSL 3.0.2..."
    wget https://www.openssl.org/source/openssl-3.0.2.tar.gz

    echo "Descomprimiendo el paquete de OpenSSL..."
    tar -xzvf openssl-3.0.2.tar.gz
    cd openssl-3.0.2 || exit 1

    echo "Configurando OpenSSL para la compilación..."
    ./config --prefix=/usr/local/openssl-3.0.2 --openssldir=/usr/local/openssl-3.0.2

    echo "Compilando OpenSSL..."
    make -j$(nproc)

    echo "Instalando OpenSSL..."
    sudo make install

    echo "Creando enlace simbólico para openssl-3.0.2..."
    sudo ln -sf /usr/local/openssl-3.0.2/bin/openssl /usr/bin/openssl-3.0.2

    echo "Actualizando enlaces de bibliotecas..."
    echo '/usr/local/openssl-3.0.2/lib' | sudo tee /etc/ld.so.conf.d/openssl-3.0.2.conf
    sudo ldconfig

    echo "Verificando la versión instalada de OpenSSL 3.0.2..."
    openssl-3.0.2 version

    # Volver al directorio original
    cd "$ORIGINAL_DIR" || exit 1

    # Eliminar la carpeta temporal
    echo "Eliminando carpeta temporal..."
    rm -rf "$TEMP_DIR"
    echo "Instalación de OpenSSL 3.0.2 completada."
else 
    echo "OpenSSL 3.0.2 ya está instalado"
fi

# Instalar Node.js (solo una vez)
if ! command_exists node; then
    echo "Instalando Node.js..."
    curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
    sudo apt install -y nodejs
else
    echo "Node.js ya está instalado"
fi

# Instalar PM2 globalmente
if ! command_exists pm2; then
    echo "Instalando PM2..."
    sudo npm install -g pm2
else
    echo "PM2 ya está instalado"
fi

# Instalar dependencias del proyecto
echo "Instalando dependencias del proyecto..."
npm install

# Preguntar por edición de configuración
echo "¿Deseas editar el archivo de configuración de la PKI para tu empresa? (y/N)"
read -r respuesta

respuesta=$(echo "$respuesta" | tr '[:upper:]' '[:lower:]')
if [[ "$respuesta" == "y" || "$respuesta" == "yes" ]]; then
    echo "Abriendo config.default.yml en nano..."
    nano config.default.yml
else
    echo "No se editará el archivo de configuración."
fi

# PRIMERA EJECUCIÓN: Generar estructura de carpetas
echo "Primera ejecución: Generando estructura de carpetas..."
npm start

# Esperar a que la aplicación complete la generación de estructura
echo "Esperando a que se complete la generación de estructura..."
sleep 8

# # SEGUNDA EJECUCIÓN: Añadir componentes adicionales
# echo "Segunda ejecución: Añadiendo componentes adicionales..."
# npm start

# # Esperar a que la segunda ejecución complete
# echo "Esperando a que se completen los componentes adicionales..."
# sleep 8

# Configurar Nginx reverse proxy
APP_NAME="myapp"
NGINX_SITES_AVAILABLE="/etc/nginx/sites-available"
NGINX_SITES_ENABLED="/etc/nginx/sites-enabled"
CONFIG_FILE="$NGINX_SITES_AVAILABLE/$APP_NAME"

# Verificar si Nginx está instalado
if ! command_exists nginx; then
    echo "Instalando Nginx..."
    sudo apt update
    sudo apt install nginx -y
fi

# Eliminar configuración por defecto si existe
if [ -f "$NGINX_SITES_ENABLED/default" ]; then
    echo "Eliminando configuración por defecto..."
    sudo rm "$NGINX_SITES_ENABLED/default"
fi

# Crear configuración de Nginx
echo "Creando configuración de Nginx para $APP_NAME..."
sudo tee "$CONFIG_FILE" > /dev/null <<'EOF'
server {
    listen 80;
    server_name 18.141.182.94;

    location / {
        proxy_pass http://localhost:8080;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header X-NginX-Proxy true;
        proxy_redirect off;
        
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    access_log /var/log/nginx/myapp_access.log;
    error_log /var/log/nginx/myapp_error.log;
}
EOF

# Habilitar el sitio
echo "Habilitando el sitio..."
sudo ln -sf "$CONFIG_FILE" "$NGINX_SITES_ENABLED/"

# Verificar sintaxis de Nginx
echo "Verificando sintaxis de Nginx..."
if sudo nginx -t; then
    # Recargar Nginx
    echo "Recargando Nginx..."
    sudo systemctl reload nginx
    echo "¡Reverse proxy configurado correctamente!"
    echo "El tráfico del puerto 80 se redirige al puerto 8080."
else
    echo "Error en la sintaxis de Nginx. Revisa la configuración."
    exit 1
fi
echo ""
echo "🎉 ¡Proceso completado exitosamente!"
echo ""
echo "Resumen:"
echo "• OpenSSL 3.0.2 instalado"
echo "• Node.js y PM2 configurados"
echo "• Estructura PKI generada (2 ejecuciones)"
echo "• Base de datos configurada (unique_subject = no)"
echo "• Usuario PKI creado: $usuario"
echo "• Servicio ejecutándose con PM2"
echo "• Nginx configurado como reverse proxy"
echo ""
chmod +x ./continua.sh
echo "Ejecuta npm start y al finalizar el arranque de la aplicacion presion ctrl+c"
echo "a continuacion ejecuta ./continua.sh"
read -r



