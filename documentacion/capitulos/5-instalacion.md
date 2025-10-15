# 5. Instalación y Preparación del Entorno

## 5.1 Requisitos del Sistema

### 5.1.1 Requisitos mínimos

```mermaid
graph TB
    subgraph "Requisitos Mínimos"
        A[Sistema Operativo] --> A1[Linux/Unix<br/>Windows con WSL]
        B[Software Base] --> B1[Node.js >= 14.x]
        B --> B2[OpenSSL >= 3.0.2]
        C[Hardware] --> C1[CPU 2 cores]
        C --> C2[RAM 4GB]
        C --> C3[Disco 10GB]
    end
```

### 5.1.2 Requisitos recomendados

```mermaid
graph TB
    subgraph "Requisitos Recomendados"
        A[Sistema Operativo] --> A1[Linux Server<br/>Ubuntu/RHEL]
        B[Software] --> B1[Node.js >= 16.x]
        B --> B2[OpenSSL >= 3.0.2]
        B --> B3[PM2]
        C[Hardware] --> C1[CPU 4+ cores]
        C --> C2[RAM 8GB+]
        C --> C3[SSD 20GB+]
        D[Red] --> D1[Conexión Estable]
        D --> D2[IP Fija]
    end
```

## 5.2 Instalación del CLI nodepki-client

### 5.2.1 Clonación del repositorio

```bash
# Clonar el repositorio
git clone https://github.com/DeployWe-go/PKICore.git
cd PKICore
```

### 5.2.2 Instalación de dependencias

```mermaid
flowchart TB
    subgraph "Proceso de Instalación"
        A[Verificar Node.js] --> B{Node.js >= 14.x?}
        B -->|Sí| C[npm install]
        B -->|No| D[Actualizar Node.js]
        D --> C
        C --> E[Instalar PM2]
        E --> F[Verificar Instalación]
    end
```

Comandos de instalación:

```bash
# Actualizar sistema y repositorios
sudo apt update
sudo apt install -y build-essential python3

# Instalar Node.js
curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
sudo apt install -y nodejs

# Instalar dependencias del proyecto
sudo npm install
sudo npm install -g pm2
```

### 5.2.3 Instalación global

```bash
# Instalación global (opcional)
sudo npm install -g .
```

## 5.3 Verificación del entorno

### 5.3.1 Verificación de nodepki

```mermaid
sequenceDiagram
    participant U as Usuario
    participant CLI as nodepki
    participant SYS as Sistema

    U->>CLI: nodepki --version
    CLI->>SYS: Verificar instalación
    SYS-->>CLI: Estado
    CLI-->>U: Versión y estado
```

### 5.3.2 Verificación de OpenSSL

```mermaid
flowchart TB
    subgraph "Verificación OpenSSL"
        A[Verificar Versión] --> B{OpenSSL 3.0.2?}
        B -->|Sí| C[Verificar Funcionalidad]
        B -->|No| D[Instalar OpenSSL]
        D --> E[Configurar OpenSSL]
        E --> C
        C --> F[Verificar Permisos]
    end
```

### 5.3.3 Verificación del entorno de archivos

```mermaid
graph TB
    subgraph "Estructura de Archivos"
        A[Verificar Directorios] --> B[/data/]
        A --> C[/config/]
        A --> D[/mypki/]

        B --> B1[Permisos]
        C --> C1[Configuración]
        D --> D1[Estructura PKI]
    end
```

## 5.4 Configuración personalizada

```yaml
# Ejemplo de personalización en config.yml
server:
  ip: 0.0.0.0
  http:
    domain: your-domain.com
    port: 80
  ocsp:
    domain: ocsp.your-domain.com
    port: 8777

datos:
  emailAddress: your-email@domain.com
  notice1: Your custom notice
```

## 5.5 Inicialización de la estructura base

```mermaid
sequenceDiagram
    participant A as Admin
    participant S as Sistema
    participant F as FileSystem

    A->>S: Iniciar setup
    S->>F: Crear estructura
    F-->>S: Estructura creada
    S->>F: Generar CA
    F-->>S: CA generada
    S->>F: Configurar servicios
    F-->>S: Servicios configurados
    S-->>A: Setup completado
```

## 5.6 Ejecución en entornos específicos

### 5.6.1 Entorno de Desarrollo

```mermaid
graph TB
    subgraph "Desarrollo"
        A[npm start] --> B[Modo Debug]
        B --> C[Hot Reload]
        C --> D[Logs Detallados]
    end
```

### 5.6.2 Entorno de Pruebas Automatizadas

```mermaid
graph LR
    subgraph "Testing"
        A[Test Suite] --> B[Unit Tests]
        A --> C[Integration]
        A --> D[E2E Tests]
    end
```

### 5.6.3 Entorno de Producción

```mermaid
graph TB
    subgraph "Producción"
        A[PM2] --> B[Cluster Mode]
        B --> C[Load Balancing]
        C --> D[Auto-restart]
        D --> E[Logs]
    end
```

## 5.7 Consideraciones de seguridad

```mermaid
mindmap
  root((Seguridad))
    Permisos
      Archivos
      Directorios
      Claves
    Acceso
      Usuarios
      Roles
      ACLs
    Monitoreo
      Logs
      Alertas
      Auditoría
    Backup
      Configuración
      Claves
      Certificados
```

## 5.8 Integración con herramientas externas

```mermaid
graph LR
    subgraph "Integraciones"
        A[PKICore] --> B[WhatsApp Alerts]
        A --> C[Monitoring Tools]
        A --> D[Logging Systems]
        A --> E[Backup Solutions]
    end
```

### Ejemplos de integración:

1. **Sistema de Alertas WhatsApp**

```javascript
// Ejemplo de integración con WhatsApp
const sendWhatsapp = require("./api/whatsappAlert.js");
sendWhatsapp.sendMessage("Alerta: Evento crítico detectado");
```

2. **Monitoreo con PM2**

```bash
# Configuración de PM2
pm2 start server.js --name pkicore --watch
pm2 monit
```

3. **Logging System**

```javascript
const log = require("fancy-log");
log.error("Error crítico detectado");
log.info("Operación completada con éxito");
```
