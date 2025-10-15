# 9. Administración y Monitoreo de la CA

## 9.1 ¿Por qué es importante el monitoreo de la CA?

```mermaid
mindmap
  root((Monitoreo CA))
    Seguridad
      Detección temprana
      Prevención incidentes
      Respuesta rápida
    Disponibilidad
      Servicios activos
      Rendimiento óptimo
      Continuidad operativa
    Cumplimiento
      Políticas
      Regulaciones
      Auditorías
```

El monitoreo de la CA es crucial para:

- Mantener la seguridad del sistema
- Asegurar la disponibilidad de servicios
- Garantizar el cumplimiento normativo
- Prevenir y detectar incidentes

## 9.2 Comando para verificar el estado: ca-status

```mermaid
flowchart TB
    subgraph "Verificación de Estado"
        A[ca-status] --> B{Verificar CA}
        B --> C[Root CA]
        B --> D[Intermediate CA]

        C --> E[Certificado]
        C --> F[CRL]

        D --> G[Certificado]
        D --> H[CRL]
        D --> I[OCSP]
    end
```

### Implementación de verificación:

```javascript
// Ejemplo de verificación de estado
const checkCAStatus = async () => {
    try {
        // Verificar CA Raíz
        await verifyRootCA();
        // Verificar CA Intermedia
        await verifyIntermediateCA();
        // Verificar servicios
        await verifyServices();
        // Verificar archivos de control
        await verifyControlFiles();

        return { status: 'OK', details: {...} };
    } catch (error) {
        return { status: 'ERROR', error: error.message };
    }
};
```

## 9.3 Archivos de control: index.txt, serial, crlnumber

```mermaid
graph TB
    subgraph "Archivos de Control"
        A[index.txt] --> A1[Base de datos<br/>certificados]
        A --> A2[Estado certificados]

        B[serial] --> B1[Número serie<br/>siguiente]

        C[crlnumber] --> C1[Número CRL<br/>siguiente]
    end
```

### Estructura de index.txt:

```text
# Formato: estado|fecha_expiración|fecha_revocación|serial|unknown|subject
V |250825120000Z|         |1234|unknown|/C=EC/ST=PICHINCHA/O=Empresa/CN=usuario@empresa.com
R |250825120000Z|250725120000Z|1235|unknown|/C=EC/ST=PICHINCHA/O=Empresa/CN=revocado@empresa.com
```

## 9.4 Verificación de CRLs

```mermaid
sequenceDiagram
    participant S as Sistema
    participant CRL as CRL
    participant V as Validador
    participant A as Alertas

    S->>CRL: Verifica validez
    CRL-->>S: Estado
    S->>V: Valida formato
    V-->>S: Resultado
    S->>A: Notifica si hay problemas
```

### Verificación automática:

```javascript
// Verificación periódica de CRL
const verifyCRL = async () => {
  const crlPath = global.paths.pkipath + "intermediate/crl/crl.pem";

  try {
    const crlData = await fs.readFile(crlPath);
    const result = await validateCRL(crlData);

    if (result.needsUpdate) {
      await generateNewCRL();
      sendWhatsapp.sendMessage("CRL actualizada");
    }
  } catch (error) {
    sendWhatsapp.sendMessage("Error en CRL: " + error.message);
  }
};
```

## 9.5 Monitoreo de expiraciones

```mermaid
graph TB
    subgraph "Sistema de Monitoreo"
        A[Monitor] --> B[Certificados]
        A --> C[CRLs]

        B --> D[Próximos a expirar]
        B --> E[Expirados]

        C --> F[Validez CRL]
        C --> G[Próxima actualización]
    end
```

### Sistema de alertas:

```javascript
// Monitoreo de expiraciones
const checkExpirations = async () => {
  const warnDays = 30; // Días de advertencia

  const expiringCerts = await findExpiringCertificates(warnDays);
  if (expiringCerts.length > 0) {
    sendWhatsapp.sendMessage(
      `${expiringCerts.length} certificados próximos a expirar`
    );
  }
};
```

## 9.6 Automatización de tareas administrativas

```mermaid
graph LR
    subgraph "Tareas Automatizadas"
        A[Scheduler] --> B[CRL Update]
        A --> C[Backup]
        A --> D[Monitoreo]
        A --> E[Limpieza]
    end
```

### Implementación con PM2:

```javascript
// Configuración de tareas programadas
module.exports = {
  apps: [
    {
      name: "PKICore",
      script: "server.js",
      cron_restart: "0 0 * * *",
      watch: true,
      env: {
        NODE_ENV: "production",
      },
    },
  ],
};
```

## 9.7 Auditoría de operaciones

```mermaid
graph TB
    subgraph "Sistema de Auditoría"
        A[Eventos] --> B[Log]
        B --> C[Almacenamiento]
        C --> D[Análisis]
        D --> E[Reportes]
    end
```

### Sistema de logging:

```javascript
// Sistema de auditoría
const auditLog = (event, details) => {
  const entry = {
    timestamp: new Date(),
    event: event,
    details: details,
    user: getCurrentUser(),
    ip: getClientIP(),
  };

  log.info(JSON.stringify(entry));
};
```

## 9.8 Roles y responsabilidades

```mermaid
mindmap
  root((Roles))
    Administrador CA
      Gestión claves
      Políticas
      Configuración
    Operador
      Emisión
      Revocación
      Monitoreo
    Auditor
      Revisión logs
      Cumplimiento
      Reportes
```

## 9.9 Validación externa de certificados

```mermaid
sequenceDiagram
    participant E as Entidad Externa
    participant V as Validador
    participant CA as Sistema CA
    participant O as OCSP

    E->>V: Solicita validación
    V->>CA: Verifica certificado
    V->>O: Consulta estado
    O-->>V: Responde estado
    V-->>E: Resultado validación
```

## 9.10 Herramientas útiles para monitoreo

```mermaid
graph TB
    subgraph "Stack de Monitoreo"
        A[PM2] --> B[Monitoreo proceso]
        C[WhatsApp] --> D[Alertas]
        E[Scripts] --> F[Verificaciones]
        G[Logs] --> H[Análisis]
    end
```

### Herramientas principales:

1. **Monitoreo de Procesos**

   ```bash
   # Monitoreo con PM2
   pm2 monit
   pm2 logs PKICore
   ```

2. **Verificación de Servicios**

   ```bash
   # Verificar OCSP
   openssl ocsp -CAfile ca-chain.pem -url http://ocsp.example.com -resp_text

   # Verificar CRL
   openssl crl -in crl.pem -text -noout
   ```

3. **Alertas y Notificaciones**

   ```javascript
   // Sistema de alertas WhatsApp
   const alertSystem = {
     critical: (msg) => sendWhatsapp.sendMessage("🔴 CRÍTICO: " + msg),
     warning: (msg) => sendWhatsapp.sendMessage("🟡 ADVERTENCIA: " + msg),
     info: (msg) => sendWhatsapp.sendMessage("🔵 INFO: " + msg),
   };
   ```

4. **Scripts de Mantenimiento**

   ```bash
   # Limpieza de archivos temporales
   find /tmp -name "temp-*" -mtime +7 -delete

   # Backup de configuración
   tar -czf backup-$(date +%Y%m%d).tar.gz /data/config/
   ```
