# Capítulo 13: Buenas Prácticas de Uso

## 13.1 Gestión del ciclo de vida de certificados

### 13.1.1 Emisión controlada

La emisión de certificados debe seguir un proceso controlado y documentado:

```mermaid
graph TB
    A[Solicitud] --> B{Validación}
    B -->|Aprobada| C[Generación]
    B -->|Rechazada| D[Notificación]
    C --> E[Entrega]
    E --> F[Registro]

    style A fill:#f9f,stroke:#333
    style B fill:#bbf,stroke:#333
    style C fill:#bfb,stroke:#333
    style D fill:#fbb,stroke:#333
```

### 13.1.2 Renovación anticipada

Proceso de renovación proactiva:

1. Monitoreo de fechas de expiración
2. Notificación anticipada (90, 60, 30 días)
3. Proceso de renovación automática
4. Validación de renovación

```javascript
class CertificateRenewalManager {
  async checkExpiringCertificates() {
    const thresholds = [90, 60, 30];
    const certs = await this.getCertificates();

    for (const cert of certs) {
      const daysToExpire = this.calculateDaysToExpire(cert);
      if (thresholds.includes(daysToExpire)) {
        await this.notifyExpiration(cert, daysToExpire);
      }
    }
  }
}
```

### 13.1.3 Revocación inmediata

Procedimiento de revocación:

```mermaid
sequenceDiagram
    participant Usuario
    participant Sistema
    participant CA
    participant CRL

    Usuario->>Sistema: Solicita revocación
    Sistema->>CA: Valida solicitud
    CA->>CA: Revoca certificado
    CA->>CRL: Actualiza CRL
    CA->>Sistema: Confirma revocación
    Sistema->>Usuario: Notifica resultado
```

## 13.2 Organización del entorno

### 13.2.1 Separación de ambientes

Estructura recomendada:

```
pki/
├── development/
│   ├── ca/
│   ├── certs/
│   └── config/
├── testing/
│   ├── ca/
│   ├── certs/
│   └── config/
└── production/
    ├── ca/
    ├── certs/
    └── config/
```

### 13.2.2 Estructura clara de archivos

Organización de archivos:

```yaml
file_structure:
  ca:
    root:
      - private/
      - certs/
      - newcerts/
      - crl/
    intermediate:
      - private/
      - certs/
      - newcerts/
      - crl/
  config:
    - templates/
    - policies/
    - scripts/
```

### 13.2.3 Políticas de nomenclatura

Convenciones de nombres:

```yaml
naming_conventions:
  certificates:
    pattern: "{type}_{entity}_{date}_{serial}"
    examples:
      - "user_john.doe_20250828_001"
      - "server_api.example.com_20250828_002"

  private_keys:
    pattern: "{cert_name}.key"

  csr:
    pattern: "{cert_name}.csr"

  crl:
    pattern: "{ca_name}_{timestamp}.crl"
```

## 13.3 Automatización segura

### 13.3.1 Scripts confiables

Ejemplo de script seguro:

```javascript
#!/usr/bin/env node
const { execSync } = require("child_process");
const crypto = require("crypto");

class SecureScript {
  constructor() {
    this.validateEnvironment();
    this.setupLogging();
  }

  validateEnvironment() {
    // Verificar permisos
    // Validar configuración
    // Comprobar dependencias
  }

  executeCommand(cmd, args) {
    // Sanitización
    // Logging
    // Control de errores
  }
}
```

### 13.3.2 Integración con CI/CD

Pipeline de certificados:

```yaml
pipeline:
  stages:
    - validation:
        steps:
          - verify_request
          - check_policy
          - validate_data

    - generation:
        steps:
          - generate_key
          - create_csr
          - sign_certificate

    - deployment:
        steps:
          - backup_existing
          - deploy_new
          - verify_deployment
```

### 13.3.3 Generación periódica de la CRL

Automatización de CRL:

```mermaid
graph TB
    A[Cron Job] -->|Diario| B[Verificar Revocaciones]
    B --> C{Cambios?}
    C -->|Sí| D[Generar CRL]
    C -->|No| E[Mantener CRL]
    D --> F[Publicar CRL]
    F --> G[Notificar]
```

## 13.4 Documentación y comunicación interna

### 13.4.1 Procedimientos documentados

Estructura de documentación:

```markdown
# Procedimiento: Emisión de Certificado

## 1. Objetivo

## 2. Alcance

## 3. Responsables

## 4. Procedimiento

4.1 Validación de solicitud
4.2 Generación de certificado
4.3 Entrega y registro

## 5. Referencias

## 6. Registros
```

### 13.4.2 Manual para usuarios

Guías de usuario:

- Instalación y configuración
- Operaciones comunes
- Resolución de problemas
- FAQs y ejemplos

### 13.4.3 Soporte y canales de comunicación

Canales de soporte:

```mermaid
graph LR
    A[Usuario] --> B[Ticket System]
    A --> C[Email]
    A --> D[Chat]
    B --> E[Nivel 1]
    E --> F[Nivel 2]
    F --> G[Nivel 3]
```

## 13.5 Auditoría y trazabilidad

### 13.5.1 Registro de operaciones

Sistema de logging:

```javascript
class AuditLogger {
  logOperation(operation, details) {
    const entry = {
      timestamp: new Date(),
      operation,
      details,
      user: this.getCurrentUser(),
      system: this.getSystemInfo(),
      hash: this.calculateHash(),
    };

    this.persistLog(entry);
  }
}
```

### 13.5.2 Archivos trazables

Estructura de logs:

```yaml
audit_log:
  format:
    - timestamp
    - operation_id
    - user_id
    - action
    - status
    - details
    - hash

  storage:
    type: append-only
    retention: 7-years
    encryption: AES-256
```

### 13.5.3 Exportación para informes

Generación de reportes:

```mermaid
graph TB
    A[Logs] --> B[Procesamiento]
    B --> C[Filtrado]
    C --> D[Agregación]
    D --> E[Formato]
    E --> F[Exportación]
```

## 13.6 Interacción con otros sistemas

### 13.6.1 Publicación de certificados y CRLs

Proceso de publicación:

```mermaid
sequenceDiagram
    participant CA
    participant FileSystem
    participant WebServer
    participant CDN

    CA->>FileSystem: Guarda certificado/CRL
    FileSystem->>WebServer: Actualiza archivos
    WebServer->>CDN: Propaga cambios
    CDN->>CDN: Invalida cache
```

### 13.6.2 Validación OCSP

Configuración OCSP:

```yaml
ocsp:
  server:
    port: 2560
    workers: 4
    cache_ttl: 3600

  responder:
    cert: /ca/intermediate/certs/ocsp.crt
    key: /ca/intermediate/private/ocsp.key
```

## 13.7 Seguridad operacional

Medidas de seguridad:

1. **Control de acceso**

   - Autenticación multifactor
   - Registro de accesos
   - Rotación de credenciales

2. **Monitoreo**

   - Alertas en tiempo real
   - Métricas de sistema
   - Detección de anomalías

3. **Mantenimiento**
   - Actualizaciones planificadas
   - Verificaciones periódicas
   - Limpieza de datos

## 13.8 Planificación de rotación de certificados

Estrategia de rotación:

```mermaid
gantt
    title Rotación de Certificados
    dateFormat YYYY-MM-DD

    section CA Raíz
    Validación    :2025-08-28, 30d
    Generación    :2025-09-27, 14d
    Distribución  :2025-10-11, 7d

    section CA Intermedia
    Planificación :2025-11-01, 21d
    Ejecución     :2025-11-22, 14d
```

## 13.9 Respuesta ante incidentes

Plan de respuesta:

1. **Detección**

   - Monitoreo continuo
   - Alertas automáticas
   - Reportes de usuarios

2. **Contención**

   - Revocación inmediata
   - Aislamiento de sistemas
   - Backup de evidencias

3. **Erradicación**

   - Análisis de causa raíz
   - Corrección de vulnerabilidades
   - Actualización de sistemas

4. **Recuperación**

   - Restauración de servicios
   - Emisión de nuevos certificados
   - Verificación de integridad

5. **Lecciones aprendidas**
   - Documentación del incidente
   - Actualización de procedimientos
   - Capacitación del equipo
