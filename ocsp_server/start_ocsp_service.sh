#!/bin/bash
# Script para crear y levantar el servicio OCSP Responder

if [ "$EUID" -ne 0 ]; then
  echo "Este script debe ejecutarse con sudo o como root."
  exit 1
fi

read -p "¿Cuál es el WorkingDirectory absoluto? [/var/pki_server/data/mypki/intermediate]: " WORKDIR
WORKDIR=${WORKDIR:-/var/pki_server/data/mypki/intermediate}

read -p "¿Cuál es el puerto OCSP? [8888]: " PORT
PORT=${PORT:-8888}

SERVICE_FILE="/etc/systemd/system/ocsp_service.service"

cat > "$SERVICE_FILE" <<EOF
[Unit]
Description=OpenSSL OCSP Responder
After=network.target

[Service]
Type=simple
# User=tu_usuario
WorkingDirectory=$WORKDIR
ExecStart=/usr/bin/openssl ocsp -index index.db -port $PORT -rsigner ocsp/ocsp.crt -rkey ocsp/ocsp.key -CA ca-chain.crt -passin pass:12345
Restart=always

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable ocsp_service
sudo systemctl restart ocsp_service
sudo systemctl status ocsp_service --no-pager

echo "Servicio OCSP creado y levantado en el puerto $PORT con WorkingDirectory $WORKDIR."
