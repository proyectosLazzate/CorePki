# Capítulo 15: Preguntas Frecuentes (FAQ)

## 15.1 Configuración general

### P: ¿Cómo configuro el sistema para un nuevo entorno?

**R:** Para configurar un nuevo entorno:

1. Copie `config.default.yml` a `config.yml`
2. Modifique los parámetros según su entorno
3. Verifique los permisos de directorios
4. Ejecute la inicialización del sistema

### P: ¿Dónde se almacenan los certificados por defecto?

**R:** La estructura por defecto es:

```
/data/mypki/
├── root/
│   ├── certs/
│   └── private/
└── intermediate/
    ├── certs/
    └── private/
```

### P: ¿Cómo cambio el nombre de la CA?

**R:** En el archivo `config.yml`:

```yaml
ca:
  root:
    commonname: "Mi Nueva CA Raíz"
  intermediate:
    commonname: "Mi Nueva CA Emisora"
```

## 15.2 Emisión de certificados

### P: ¿Por qué falla la emisión con error "Key size too small"?

**R:** La configuración actual requiere un tamaño mínimo de clave. Verifique:

```javascript
// Ejemplo de generación correcta
const keyOptions = {
  size: 4096, // Mínimo requerido
  algorithm: "RSA",
};
```

### P: ¿Cómo emito un certificado con campos personalizados?

**R:** Use el siguiente formato en la solicitud:

```yaml
certificate:
  subject:
    CN: "nombre.dominio.com"
    O: "Mi Organización"
    OU: "Departamento"
    custom:
      - OID: "1.2.3.4.5.6"
        value: "Valor personalizado"
```

### P: ¿Cuál es el proceso para renovación de certificados?

**R:** El proceso es:

```mermaid
graph TB
    A[Verificar Expiración] -->|30 días antes| B[Generar nuevo CSR]
    B --> C[Emitir nuevo certificado]
    C --> D[Respaldar anterior]
    D --> E[Instalar nuevo]
    E --> F[Verificar servicios]
```

## 15.3 Revocación y CRLs

### P: ¿Por qué no se actualiza la CRL?

**R:** Verifique:

1. Permisos del directorio CRL
2. Configuración del cron job
3. Logs de error en la generación

```javascript
// Ejemplo de verificación
async function verificarCRL() {
  const crlPath = "/path/to/crl.pem";
  const stats = await fs.stat(crlPath);
  const edad = Date.now() - stats.mtime;
  if (edad > 86400000) {
    // 24 horas
    console.warn("CRL desactualizada");
  }
}
```

### P: ¿Cómo configuro la publicación automática de CRL?

**R:** Configure el servicio en `config.yml`:

```yaml
crl:
  auto_publish: true
  interval: 86400 # 24 horas
  endpoints:
    - http://crl.midominio.com/ca.crl
    - ldap://ldap.midominio.com/cn=crl
```

## 15.4 Troubleshooting

### P: Error "Cannot find CA private key"

**R:** Verifique:

```mermaid
graph TB
    A[Error] --> B{Verificar}
    B --> C[Permisos archivo]
    B --> D[Ubicación correcta]
    B --> E[Nombre archivo]
    C --> F[Resolver]
    D --> F
    E --> F
```

### P: ¿Cómo diagnostico problemas de conexión OCSP?

**R:** Utilice el siguiente checklist:

1. Verifique el servicio OCSP:

```bash
openssl ocsp -url http://ocsp.domain.com -CAfile ca.crt
```

2. Revise los logs:

```javascript
const diagnostico = {
  servicio: "OCSP",
  verificaciones: [
    "Conectividad",
    "Certificado responder",
    "Firma respuesta",
    "Tiempo respuesta",
  ],
};
```

## 15.5 Seguridad

### P: ¿Cómo protejo las claves privadas?

**R:** Implemente estas medidas:

```yaml
security_measures:
  file_permissions: "0600"
  encryption: "AES-256-GCM"
  hardware_protection: "HSM"
  access_control:
    - role_based
    - multi_factor
    - audit_logging
```

### P: ¿Qué hacer si se compromete una clave?

**R:** Siga este procedimiento:

```mermaid
sequenceDiagram
    participant Admin
    participant CA
    participant CRL
    participant Sistemas

    Admin->>CA: Revocar certificado
    CA->>CRL: Actualizar CRL
    CA->>Sistemas: Notificar compromiso
    Sistemas->>Sistemas: Actualizar confianza
    Admin->>Admin: Documentar incidente
```

## 15.6 Integraciones

### P: ¿Cómo integro con un sistema de gestión documental?

**R:** Utilice la API REST:

```javascript
const integracion = {
  endpoints: {
    emitir: "/api/v1/certificates",
    revocar: "/api/v1/certificates/revoke",
    validar: "/api/v1/certificates/validate",
  },
  autenticacion: {
    tipo: "JWT",
    roles: ["emisor", "validador"],
  },
};
```

### P: ¿Cómo configuro la validación OCSP?

**R:** Configure el respondedor OCSP:

```yaml
ocsp:
  responder:
    url: "http://ocsp.domain.com"
    cert: "/path/to/ocsp.crt"
    key: "/path/to/ocsp.key"
  options:
    cache_timeout: 3600
    max_age: 3600
```

## 15.7 Cadena de confianza

### P: ¿Cómo verifico la cadena de certificados?

**R:** Utilice el siguiente proceso:

```mermaid
graph TB
    A[Certificado Final] --> B[Verificar Firma]
    B --> C[Verificar CA Intermedia]
    C --> D[Verificar CA Raíz]
    D --> E[Verificar Confianza]

    B --> F[Verificar Validez]
    C --> F
    D --> F
```

### P: ¿Por qué aparece "Certificate chain incomplete"?

**R:** Verifique la instalación completa:

```javascript
async function verificarCadena(cert) {
  const cadena = ["cert.pem", "intermediate.pem", "root.pem"];

  for (const certificado of cadena) {
    await validarCertificado(certificado);
  }
}
```

### P: ¿Cómo distribuyo la cadena de certificados?

**R:** Implemente los siguientes endpoints:

```javascript
// Ejemplo basado en el código actual de publicDl.js
app.get("/public/ca/chain/cert", (req, res) => {
  const chain = fs.readFileSync(
    global.paths.pkipath + "intermediate/.ca-chain.crt"
  );

  res.setHeader("Content-type", "application/x-pem-file");
  res.setHeader("Content-disposition", "attachment; filename=ca-chain.crt");

  res.end(chain);
});
```
