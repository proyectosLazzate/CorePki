# 7. Emisión de Certificados

## 7.1 ¿Qué es un certificado digital PKCS12?

```mermaid
mindmap
  root((PKCS12))
    Contenedor
      Certificado digital
      Clave privada
      Cadena de certificación
    Seguridad
      Encriptación
      Contraseña
      Protección de clave
    Estándar
      Formato .p12
      Formato .pfx
      Compatibilidad
```

PKCS12 (Public Key Cryptography Standards #12) es un formato de archivo que almacena:

- Certificado digital del usuario
- Clave privada correspondiente
- Opcionalmente, la cadena completa de certificación
- Todo protegido por contraseña

## 7.2 Flujo general de emisión

```mermaid
sequenceDiagram
    participant C as Cliente
    participant S as Servidor PKI
    participant CA as CA Intermedia
    participant DB as Base de Datos

    C->>S: Solicita certificado
    S->>S: Valida solicitud
    S->>S: Genera par de claves
    S->>S: Crea CSR
    S->>CA: Envía CSR
    CA->>CA: Firma certificado
    CA-->>S: Devuelve certificado
    S->>S: Genera PKCS12
    S->>DB: Registra certificado
    S-->>C: Entrega PKCS12
```

## 7.3 Comando para generar claves y CSR

```mermaid
graph TB
    subgraph "Generación de Claves y CSR"
        A[Generar RSA] --> B[Crear CSR]
        B --> C[Validar CSR]

        D[Parámetros] --> A
        D --> B

        E[Configuración] --> B
        E --> C
    end
```

### Ejemplo de generación:

```bash
# Generar clave privada RSA
openssl genrsa -out private.key 2048

# Generar CSR
openssl req -new -key private.key -out request.csr \
    -subj "/C=EC/ST=PICHINCHA/L=QUITO/O=Empresa/CN=usuario@empresa.com"
```

## 7.4 Comando para emitir el certificado

```mermaid
flowchart TB
    subgraph "Proceso de Emisión"
        A[Recibir CSR] --> B{Validar CSR}
        B -->|Válido| C[Firmar con CA]
        B -->|Inválido| D[Rechazar]
        C --> E[Generar PKCS12]
        E --> F[Almacenar]
    end
```

### Proceso de emisión:

```javascript
// Ejemplo de código de emisión
certificate.request = function (req, res) {
  // Validar solicitud
  validator.validate(req.body, schema).then(function () {
    // Generar certificado
    generateCertificate(req.body).then(function (cert) {
      // Crear PKCS12
      createPKCS12(cert, privateKey, password).then(function (pkcs12) {
        // Entregar al cliente
        deliverCertificate(pkcs12, res);
      });
    });
  });
};
```

## 7.5 Duración del certificado

```mermaid
graph LR
    subgraph "Configuración de Duración"
        A[Config] --> B[Default: 1 año]
        A --> C[Máximo: 2555 días]

        D[Políticas] --> E[Renovación]
        D --> F[Revocación]
    end
```

Configuración en `config.yml`:

```yaml
cert:
  lifetime_default: 1 # años
  lifetime_max: 2555 # días
```

## 7.6 Estructura del certificado emitido

```mermaid
graph TB
    subgraph "Estructura X.509"
        A[Versión] --> B[Número Serie]
        B --> C[Algoritmo Firma]
        C --> D[Emisor]
        D --> E[Validez]
        E --> F[Sujeto]
        F --> G[Clave Pública]
        G --> H[Extensiones]

        I[Extensiones] --> J[Uso de Clave]
        I --> K[Políticas]
        I --> L[CRL/OCSP]
    end
```

## 7.7 Entrega al cliente

```mermaid
sequenceDiagram
    participant S as Sistema
    participant C as Cliente
    participant N as Notificación

    S->>S: Prepara PKCS12
    S->>C: Envía archivo
    S->>N: Envía credenciales
    S->>C: Confirma entrega
    C->>S: Confirma recepción
```

### Proceso de entrega:

1. **Preparación del paquete**

   - Certificado firmado
   - Clave privada
   - Cadena de certificación
   - Contraseña de protección

2. **Canales de entrega**
   - API REST
   - Descarga segura
   - Notificación por correo
   - Alertas por WhatsApp

## 7.8 Validación del certificado

```mermaid
flowchart TB
    subgraph "Proceso de Validación"
        A[Recibir Cert] --> B{Verificar Firma}
        B -->|OK| C{Verificar Cadena}
        B -->|Error| D[Rechazar]
        C -->|OK| E{Verificar CRL}
        C -->|Error| D
        E -->|OK| F{Verificar OCSP}
        E -->|Revocado| D
        F -->|OK| G[Aceptar]
        F -->|Revocado| D
    end
```

### Comandos de validación:

```bash
# Verificar certificado
openssl verify -CAfile chain.pem certificate.crt

# Verificar OCSP
openssl ocsp -issuer issuer.crt -cert cert.crt -url http://ocsp.example.com

# Verificar CRL
openssl crl -in crl.pem -inform PEM -text -noout
```

## 7.9 Casos de uso del certificado de firma electrónica

```mermaid
mindmap
  root((Casos de Uso))
    Documentos
      Contratos
      Facturas
      Informes
    Autenticación
      Sistemas
      Servicios web
      VPN
    Comunicaciones
      Email seguro
      Mensajería
      Documentos confidenciales
```

### Aplicaciones comunes:

1. **Firma de documentos**

   - PDF
   - Word
   - XML

2. **Autenticación**

   - Sistemas empresariales
   - Portales web
   - Servicios en línea

3. **Cifrado**
   - Correo electrónico
   - Archivos
   - Comunicaciones

## 7.10 Buenas prácticas

```mermaid
graph TB
    subgraph "Mejores Prácticas"
        A[Seguridad] --> A1[Proteger claves]
        A --> A2[Validar identidad]
        A --> A3[Auditar accesos]

        B[Operación] --> B1[Backups]
        B --> B2[Monitoreo]
        B --> B3[Documentación]

        C[Entrega] --> C1[Canal seguro]
        C --> C2[Verificación]
        C --> C3[Soporte]
    end
```

### Recomendaciones clave:

1. **Seguridad**

   - Usar claves RSA de 2048 bits o superior
   - Proteger PKCS12 con contraseñas fuertes
   - Validar identidad del solicitante
   - Mantener registros de auditoría

2. **Operación**

   - Automatizar proceso de emisión
   - Monitorear estado de certificados
   - Mantener CRL/OCSP actualizados
   - Documentar procedimientos

3. **Gestión**
   - Implementar política de renovación
   - Mantener inventario de certificados
   - Establecer procedimientos de revocación
   - Proporcionar soporte al usuario
