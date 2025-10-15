# Capítulo 16: Troubleshooting

## 16.1 Categorías de problemas

Los problemas más comunes se pueden clasificar en:

```mermaid
mindmap
  root((Problemas PKI))
    Configuración
      YAML
      Permisos
      Rutas
    Certificados
      Emisión
      Revocación
      Validación
    OpenSSL
      Versión
      Comandos
      Errores
    Sistema
      Archivos
      Concurrencia
      Servicios
```

## 16.2 Diagnóstico general

### 16.2.1 Proceso sistemático de diagnóstico

```mermaid
graph TB
    A[Problema Reportado] --> B[Recolectar Información]
    B --> C[Verificar Logs]
    C --> D[Identificar Categoría]
    D --> E[Aplicar Solución]
    E --> F[Validar Resultado]
    F -->|Falla| C
    F -->|Éxito| G[Documentar]
```

### 16.2.2 Información a recolectar

```javascript
const diagnosticoInfo = {
  sistema: {
    version: process.version,
    platform: process.platform,
    openssl: getOpenSSLVersion(),
    config: getConfigPath(),
  },
  logs: {
    system: "/var/log/pki/system.log",
    error: "/var/log/pki/error.log",
    debug: "/var/log/pki/debug.log",
  },
  estados: {
    servicios: checkServices(),
    permisos: checkPermissions(),
    espacio: checkDiskSpace(),
  },
};
```

## 16.3 Errores de configuración YAML

### 16.3.1 Problemas comunes

```yaml
# Ejemplos de errores comunes
ca:
  root:  # Error: Indentación incorrecta
  commonname: "Mi CA"  # Debería estar indentado
intermediate:  # Error: Estructura incorrecta
  - commonname: "CA Intermedia"  # No debería ser una lista

# Solución correcta
ca:
  root:
    commonname: "Mi CA"
  intermediate:
    commonname: "CA Intermedia"
```

### 16.3.2 Validación de configuración

```javascript
function validateConfig(config) {
  const errors = [];

  // Verificar estructura básica
  if (!config.ca?.root?.commonname) {
    errors.push("Falta configuración CA raíz");
  }

  // Verificar rutas
  if (!fs.existsSync(config.paths.base)) {
    errors.push("Ruta base no existe");
  }

  return errors;
}
```

## 16.4 Problemas con OpenSSL

### 16.4.1 Diagnóstico OpenSSL

```mermaid
sequenceDiagram
    participant App
    participant OpenSSL
    participant Sistema

    App->>OpenSSL: Verifica versión
    OpenSSL->>Sistema: Ejecuta comando
    Sistema-->>OpenSSL: Retorna resultado
    OpenSSL-->>App: Informa estado

    Note over App,OpenSSL: Verifica compatibilidad
    Note over OpenSSL,Sistema: Verifica permisos
```

### 16.4.2 Solución de errores comunes

```javascript
class OpenSSLTroubleshooter {
  async diagnoseError(error) {
    switch (error.code) {
      case "KEY_VALUES_MISMATCH":
        return await this.fixKeyPairIssue();
      case "CERT_EXPIRED":
        return await this.handleExpiredCert();
      case "UNABLE_TO_GET_ISSUER_CERT":
        return await this.fixCertChainIssue();
      default:
        return await this.generalDiagnosis(error);
    }
  }
}
```

## 16.5 Archivos corruptos o ausentes

### 16.5.1 Verificación de integridad

```javascript
async function verifyFileIntegrity(filePath) {
  try {
    const stats = await fs.stat(filePath);
    const content = await fs.readFile(filePath);
    const hash = crypto.createHash("sha256");

    return {
      exists: true,
      size: stats.size,
      hash: hash.update(content).digest("hex"),
      permissions: stats.mode.toString(8),
      isValid: await validateFileContent(content),
    };
  } catch (error) {
    return {
      exists: false,
      error: error.message,
    };
  }
}
```

### 16.5.2 Recuperación de archivos

```mermaid
graph TB
    A[Detectar Corrupción] --> B{Backup Disponible?}
    B -->|Sí| C[Restaurar Backup]
    B -->|No| D[Regenerar Archivo]
    C --> E[Verificar Integridad]
    D --> E
    E -->|Éxito| F[Actualizar Sistema]
    E -->|Fallo| G[Escalar Problema]
```

## 16.6 Validación de certificados

### 16.6.1 Herramienta de diagnóstico

```javascript
class CertificateValidator {
  async validateCertificate(cert) {
    const checks = [
      this.checkExpiration(cert),
      this.checkSignature(cert),
      this.checkRevocation(cert),
      this.checkChain(cert),
    ];

    const results = await Promise.all(checks);
    return this.aggregateResults(results);
  }

  formatResults(results) {
    return {
      isValid: results.every((r) => r.valid),
      details: results.map((r) => ({
        check: r.name,
        status: r.valid ? "OK" : "ERROR",
        message: r.message,
      })),
    };
  }
}
```

## 16.7 Concurrencia y bloqueo

### 16.7.1 Detección de bloqueos

```mermaid
sequenceDiagram
    participant P1 as Proceso1
    participant L as Lock
    participant P2 as Proceso2

    P1->>L: Solicita bloqueo
    L->>P1: Otorga bloqueo
    P2->>L: Solicita bloqueo
    L->>P2: En espera
    Note over L: Timeout después de 30s
    L->>P2: Error de bloqueo
```

### 16.7.2 Gestión de concurrencia

```javascript
class LockManager {
  constructor() {
    this.locks = new Map();
    this.timeouts = new Map();
  }

  async acquireLock(resource, timeout = 30000) {
    if (this.locks.has(resource)) {
      throw new Error(`Recurso ${resource} bloqueado`);
    }

    this.locks.set(resource, Date.now());
    this.timeouts.set(
      resource,
      setTimeout(() => {
        this.releaseLock(resource);
      }, timeout)
    );
  }

  releaseLock(resource) {
    this.locks.delete(resource);
    clearTimeout(this.timeouts.get(resource));
    this.timeouts.delete(resource);
  }
}
```

## 16.8 CRLs y OCSP

### 16.8.1 Diagnóstico CRL

```javascript
async function diagnoseCRLIssues() {
  const checks = {
    file: await checkCRLFile(),
    signature: await verifyCRLSignature(),
    expiration: await checkCRLExpiration(),
    distribution: await validateCRLDistribution(),
  };

  return {
    status: Object.values(checks).every((c) => c.valid),
    checks,
    recommendations: generateRecommendations(checks),
  };
}
```

### 16.8.2 Problemas OCSP

```mermaid
graph TB
    A[Error OCSP] --> B{Tipo Error}
    B -->|Conexión| C[Verificar Red]
    B -->|Certificado| D[Verificar Responder]
    B -->|Respuesta| E[Verificar Estado]

    C --> F[Diagnóstico]
    D --> F
    E --> F
```

## 16.9 Herramientas útiles

### 16.9.1 Scripts de diagnóstico

```javascript
#!/usr/bin/env node
const diagnostics = {
  system: async () => {
    // Verificar estado del sistema
    const checks = [
      checkDiskSpace(),
      checkMemory(),
      checkCPU(),
      checkNetwork(),
    ];
    return await runChecks(checks);
  },

  certificates: async () => {
    // Verificar certificados
    return {
      root: await checkCertificate("root"),
      intermediate: await checkCertificate("intermediate"),
      issued: await checkIssuedCerts(),
    };
  },

  services: async () => {
    // Verificar servicios
    return {
      ocsp: await checkOCSPService(),
      crl: await checkCRLService(),
      web: await checkWebService(),
    };
  },
};
```

### 16.9.2 Comandos útiles

```bash
# Verificar certificado
openssl x509 -in cert.pem -text -noout

# Verificar CRL
openssl crl -in crl.pem -text -noout

# Verificar cadena
openssl verify -CAfile chain.pem cert.pem
```

## 16.10 Estrategias de recuperación

### 16.10.1 Plan de recuperación

```mermaid
graph TB
    A[Incidente] --> B[Evaluación]
    B --> C{Tipo}
    C -->|Datos| D[Restaurar Backup]
    C -->|Servicio| E[Reiniciar Servicio]
    C -->|Sistema| F[Recuperación Completa]

    D --> G[Verificar]
    E --> G
    F --> G
    G --> H[Documentar]
```

### 16.10.2 Procedimientos de emergencia

```javascript
class EmergencyRecovery {
  async recover(incident) {
    try {
      await this.logIncident(incident);
      await this.stopServices();
      await this.backupCurrent();
      await this.restoreFromBackup();
      await this.verifyRecovery();
      await this.startServices();
      await this.notifySuccess();
    } catch (error) {
      await this.handleRecoveryFailure(error);
    }
  }
}
```

### 16.10.3 Lista de verificación post-incidente

1. **Verificación de servicios**

   - Estado de CA
   - Respuesta OCSP
   - Publicación CRL

2. **Verificación de datos**

   - Integridad de certificados
   - Estado de backups
   - Logs de sistema

3. **Documentación**
   - Causa raíz
   - Acciones tomadas
   - Medidas preventivas
