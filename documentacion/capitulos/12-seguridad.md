# Capítulo 12: Seguridad

## 12.1 Principios fundamentales de seguridad PKI

La seguridad en una PKI se basa en varios principios fundamentales:

1. **Confidencialidad**

   - Protección de claves privadas
   - Cifrado de comunicaciones
   - Control de acceso

2. **Integridad**

   - Firmas digitales
   - Hashes criptográficos
   - Validación de datos

3. **Disponibilidad**

   - Redundancia
   - Respaldos
   - Plan de continuidad

4. **No repudio**
   - Registro de operaciones
   - Trazabilidad
   - Evidencia digital

```mermaid
graph TB
    A[Seguridad PKI] --> B[Confidencialidad]
    A --> C[Integridad]
    A --> D[Disponibilidad]
    A --> E[No Repudio]
    B --> B1[Cifrado]
    B --> B2[Control de Acceso]
    C --> C1[Firmas Digitales]
    C --> C2[Hashes]
    D --> D1[Respaldos]
    D --> D2[Alta Disponibilidad]
    E --> E1[Logs]
    E --> E2[Auditoría]
```

## 12.2 Protección de claves privadas

### 12.2.1 Clave privada de la CA raíz

La clave privada de la CA raíz requiere el máximo nivel de protección:

- Almacenamiento offline
- Cifrado AES-256
- Control de acceso físico
- Ceremonias de firma documentadas

```mermaid
sequenceDiagram
    participant Admin
    participant HSM
    participant Sistema

    Admin->>HSM: Solicita acceso
    HSM->>HSM: Valida credenciales
    HSM->>Sistema: Permite operación
    Sistema->>HSM: Solicita firma
    HSM->>HSM: Firma con clave privada
    HSM->>Sistema: Retorna firma
```

### 12.2.2 Clave privada de la CA intermedia

Protección para la CA intermedia:

- Almacenamiento seguro
- Acceso restringido
- Monitoreo continuo
- Rotación periódica

### 12.2.3 Claves privadas de clientes

Medidas para claves de usuario final:

- Generación local
- Formato PKCS#12 protegido
- Contraseñas robustas
- Entrega segura

## 12.3 Control de acceso

### 12.3.1 Separación de roles

Implementación de roles y responsabilidades:

```yaml
roles:
  ca_admin:
    - inicializar_ca
    - revocar_certificados
    - generar_crl
  operator:
    - emitir_certificados
    - validar_solicitudes
  auditor:
    - ver_logs
    - generar_reportes
```

### 12.3.2 Permisos en el sistema de archivos

Configuración de permisos:

```bash
# CA Raíz
chmod 600 /ca/root/*.key
chmod 644 /ca/root/*.crt
chmod 755 /ca/root/certs

# CA Intermedia
chmod 600 /ca/intermediate/*.key
chmod 644 /ca/intermediate/*.crt
chmod 755 /ca/intermediate/certs
```

## 12.4 Seguridad en la configuración YAML

Protección del archivo de configuración:

```yaml
security:
  encryption:
    algorithm: AES-256-GCM
    key_derivation: PBKDF2
    iterations: 100000

  access_control:
    file_permissions: 0600
    owner: pki-service
    group: pki-admin

  secrets:
    storage: vault
    engine: kv-v2
    path: pki/config
```

## 12.5 Seguridad en la red

Configuración de red segura:

```mermaid
graph TB
    subgraph DMZ
        A[API Gateway]
        B[OCSP Responder]
        C[CRL Distribution]
    end

    subgraph Internal Network
        D[CA Server]
        E[Database]
        F[HSM]
    end

    A --> D
    B --> D
    C --> D
    D --> E
    D --> F
```

## 12.6 Generación segura de certificados

Proceso de generación segura:

1. Validación de entrada
2. Generación de claves robusta
3. Verificación de CSR
4. Firma controlada

```javascript
async function generateSecureCertificate(csrData) {
  // Validar entrada
  validateCSR(csrData);

  // Verificar autenticidad
  verifyRequestAuthenticity(csrData);

  // Generar certificado
  const cert = await signCertificate(csrData, {
    secure: true,
    audit: true,
  });

  // Registrar operación
  auditLog.record("CERT_GENERATION", {
    certSerial: cert.serial,
    requestor: csrData.subject,
  });

  return cert;
}
```

## 12.7 Auditoría y registro de operaciones

Sistema de logging seguro:

```javascript
class SecureAuditLog {
  constructor() {
    this.secureStorage = new SecureStorage();
    this.hashChain = new HashChain();
  }

  record(event, data) {
    const entry = {
      timestamp: Date.now(),
      event,
      data,
      hash: this.hashChain.nextHash(data),
    };

    this.secureStorage.store(entry);
    this.notifyAuditors(entry);
  }
}
```

## 12.8 Respaldos y recuperación

Estrategia de respaldos:

```mermaid
graph LR
    A[Datos PKI] --> B[Respaldo Diario]
    A --> C[Respaldo Semanal]
    A --> D[Respaldo Mensual]

    B --> E[Almacenamiento Local]
    C --> F[Almacenamiento Offsite]
    D --> G[Almacenamiento Frío]
```

## 12.9 Seguridad en automatización

Principios de automatización segura:

1. **Validación de entrada**

   - Sanitización
   - Límites
   - Tipos de datos

2. **Control de procesos**

   - Timeouts
   - Recursos
   - Rollback

3. **Monitoreo**
   - Métricas
   - Alertas
   - Dashboard

## 12.10 Cumplimiento normativo

Aspectos de cumplimiento:

- eIDAS
- GDPR
- PSD2
- Local PKI policies

```mermaid
graph TB
    A[Cumplimiento] --> B[Políticas]
    A --> C[Procedimientos]
    A --> D[Controles]

    B --> B1[CP/CPS]
    B --> B2[Seguridad]
    C --> C1[Operación]
    C --> C2[Auditoría]
    D --> D1[Técnicos]
    D --> D2[Organizativos]
```

## 12.11 Seguridad física

Controles físicos:

1. **Acceso al sitio**

   - Control biométrico
   - Tarjetas inteligentes
   - Registro de accesos

2. **Protección ambiental**

   - Control de temperatura
   - Protección contra incendios
   - UPS y generadores

3. **Monitoreo**

   - CCTV
   - Sensores
   - Alarmas

4. **Almacenamiento seguro**
   - Cajas fuertes
   - HSMs
   - Backups offsite
