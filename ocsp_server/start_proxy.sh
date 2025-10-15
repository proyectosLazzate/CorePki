#!/bin/bash
# Script para levantar el proxy OCSP con variables de entorno y systemd


if [ "$EUID" -ne 0 ]; then
	echo "Este script debe ejecutarse con sudo o como root."
	exit 1
fi


# Usar la ruta actual como ruta del proyecto
PROJECT_DIR=$(pwd)

read -p "¿Cuál es el puerto para el proxy? [8777]: " PORT
PORT=${PORT:-8777}

read -p "¿Cuál es la URL del OCSP backend? [http://localhost:8888/ocsp]: " URL_OCSP
URL_OCSP=${URL_OCSP:-http://localhost:8888/ocsp}


read -p "¿Qué usuario debe correr el servicio? (deja vacío para root): " SERVICE_USER

# Variables de entorno
export URL_OCSP
export PORT


# Crear entorno virtual si no existe
if [ ! -d "$PROJECT_DIR/venv" ]; then
	echo "No existe entorno virtual. Creando venv..."
	echo "Instalando python3-venv..."
	apt-get update && apt-get install -y python3-venv || { echo "Error instalando python3-venv"; exit 1; }
	python3 -m venv "$PROJECT_DIR/venv"
fi

# Activar entorno virtual
VENV="$PROJECT_DIR/venv/bin/activate"
source "$VENV"

# (Opcional) Instalar dependencias si es necesario
pip install -r "$PROJECT_DIR/requirements.txt"

# Generar archivo .env para el proxy OCSP
ENV_FILE="$(dirname "$0")/.env"
echo "Generando archivo .env para el proxy OCSP..."
cat > "$ENV_FILE" <<EOL
# Archivo .env generado automáticamente por start_ocsp_service.sh
URL_OCSP=${URL_OCSP}
PORT=${PORT}
WORKDIR=${WORKDIR}
EOL
echo ".env generado en $ENV_FILE con los valores de puerto y directorio."
# Generar archivo de servicio systemd dinámicamente
SERVICE_FILE="$PROJECT_DIR/ocsp_proxy.service"
cat > "$SERVICE_FILE" <<EOF
[Unit]
Description=OCSP Proxy Flask Service
After=network.target

[Service]
Type=simple
${SERVICE_USER:+User=$SERVICE_USER}
WorkingDirectory=$PROJECT_DIR
Environment=URL_OCSP=$URL_OCSP
Environment=PORT=$PORT
ExecStart=$PROJECT_DIR/venv/bin/python proxy.py
Restart=always

[Install]
WantedBy=multi-user.target
EOF

# Instalar y levantar el servicio systemd
sudo cp "$SERVICE_FILE" /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable ocsp_proxy
sudo systemctl restart ocsp_proxy
sudo systemctl status ocsp_proxy --no-pager
echo "Servicio systemd ocsp_proxy instalado y levantado."
