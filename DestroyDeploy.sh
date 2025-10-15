#!/bin/bash

# Guardar el directorio actual
ORIGINAL_DIR=$(pwd)

# Eliminar dependencias de npm del proyecto
if [ -d "node_modules" ]; then
    echo "Eliminando dependencias de npm del proyecto..."
    rm -rf node_modules
    echo "Dependencias de npm eliminadas."
else
    echo "No se encontraron dependencias de npm en el proyecto."
fi

# Eliminar archivos de configuración específicos del proyecto
CONFIG_FILE="config.default.yml"
if [ -f "$CONFIG_FILE" ]; then
    echo "Eliminando archivo de configuración del proyecto ($CONFIG_FILE)..."
    rm -f "$CONFIG_FILE"
    echo "Archivo de configuración eliminado."
else
    echo "No se encontró el archivo de configuración del proyecto."
fi

# Eliminar archivos generados por el proyecto
GENERATED_FILES=("data/mypki/intermediate/index.db.attr" "data/mypki/intermediate/index.db" "data/mypki/intermediate/serial")
for FILE in "${GENERATED_FILES[@]}"; do
    if [ -f "$FILE" ]; then
        echo "Eliminando archivo generado: $FILE..."
        rm -f "$FILE"
        echo "Archivo eliminado."
    else
        echo "No se encontró el archivo generado: $FILE."
    fi
done

# Eliminar logs específicos del proyecto
PROJECT_LOGS=("/var/log/nginx/myapp_access.log" "/var/log/nginx/myapp_error.log")
for LOG in "${PROJECT_LOGS[@]}"; do
    if [ -f "$LOG" ]; then
        echo "Eliminando log del proyecto: $LOG..."
        sudo rm -f "$LOG"
        echo "Log eliminado."
    else
        echo "No se encontró el log del proyecto: $LOG."
    fi
done

# Volver al directorio original
cd "$ORIGINAL_DIR" || exit

# Mensaje final
echo "Despliegue destruido correctamente."
