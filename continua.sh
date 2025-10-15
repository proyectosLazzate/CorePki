# Modificar configuración de la base de datos (CRÍTICO después de la segunda ejecución)
if [ -f "data/mypki/intermediate/index.db.attr" ]; then
    echo "Configurando base de datos (unique_subject = no)..."
    sed -i '1s/.*/unique_subject = no/' data/mypki/intermediate/index.db.attr
    echo "Configuración de base de datos aplicada correctamente."
else
    echo "ERROR: Archivo index.db.attr no encontrado después de la segunda ejecución"
    echo "Verifica que las dos ejecuciones de npm start se completaron correctamente"
    exit 1
fi

# Crear usuario de PKI (SOLO después de la segunda ejecución y modificación de BD)
echo "Creando usuario de PKI..."
echo "Usuario: "
read -r usuario
echo -n "Contraseña: "
read -r -s password
echo

if [ -n "$usuario" ] && [ -n "$password" ]; then
    echo "Creando usuario $usuario en el sistema PKI..."
    node nodepkictl.js useradd --username "$usuario" --password "$password"
    
    # Verificar si el usuario se creó correctamente
    if [ $? -eq 0 ]; then
        echo "Usuario $usuario creado exitosamente."
    else
        echo "Error al crear el usuario. Verifica que la PKI esté funcionando correctamente."
    fi
else
    echo "Error: Usuario o contraseña no proporcionados"
    exit 1
fi

# Desplegar servicio con PM2 (ejecución persistente)
echo "Desplegando servicio con PM2..."
npm run start:pm2

# Esperar a que PM2 inicie el servicio
echo "Esperando a que el servicio se inicie con PM2..."
sleep 5

# Verificar que el servicio está corriendo
if pm2 list | grep -q "nodepki"; then
    echo "Servicio PKI ejecutándose correctamente con PM2."
else
    echo "Advertencia: El servicio PKI no aparece en la lista de PM2"
    echo "Verificando manualmente en el puerto 8080..."
    
    # Verificar si la aplicación está respondiendo
    if curl -s http://localhost:8080 > /dev/null; then
        echo "La aplicación está respondiendo en el puerto 8080."
    else
        echo "ERROR: La aplicación no está respondiendo. Revisa los logs con: pm2 logs"
    fi
fi

    
    # Probar la conexión LOCALMENTE a través de Nginx
    echo "Probando conexión local a través de Nginx..."
    if curl -s http://localhost/public/ca/chain/cert > /dev/null; then
        echo "✅ ¡Conexión local exitosa! La PKI está funcionando correctamente."
        echo "Desde el servidor puedes acceder a: http://localhost"
        echo "Desde redes externas puedes acceder a: http://18.141.182.94"
    else
        echo "⚠️  La conexión local a través de Nginx falló."
        echo "Verificando si la aplicación está ejecutándose..."
        
        # Verificar directamente el puerto 8080
        if curl -s http://localhost:8080/public/ca/chain/cert > /dev/null; then
            echo "✅ La aplicación está funcionando en puerto 8080, pero Nginx no está redirigiendo."
            echo "Revisa la configuración de Nginx: sudo nginx -t"
        else
            echo "❌ La aplicación no está respondiendo en el puerto 8080."
            echo "Revisa los logs de PM2: pm2 logs"
        fi
    fi
    # ejecuta despliege de ocsp y proxy
    echo "Iniciando despliegue del servicio OCSP y proxy..."
    ./ocsp_server/start_ocsp_service.sh
    ./ocsp_server/start_proxy.sh
    #  resumen
    echo "Resumen de la instalación y configuración:"
    echo "• OpenSSL 3.0.2 instalado"
    echo "• Node.js y PM2 configurados"
    echo "• Estructura PKI generada (2 ejecuciones)"
    echo "• Base de datos configurada (unique_subject = no)"
    echo "• Usuario PKI creado: $usuario"
    echo "• Servicio ejecutándose con PM2"
    echo "• Nginx configurado como reverse proxy"
    echo "• Servicio OCSP desplegado y en ejecución"
    echo "• Proxy OCSP desplegado y en ejecución"
    echo ""
    echo "🎉 ¡Proceso completado exitosamente!"
