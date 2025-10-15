# 4. Configuración del Sistema

## 4.1 ¿Qué es un archivo de configuración YAML?

YAML (YAML Ain't Markup Language) es un formato de serialización de datos diseñado para ser legible por humanos. En PKICore, se utiliza YAML para la configuración debido a:

```mermaid
graph TB
    subgraph "Ventajas YAML"
        A[Legibilidad] -->|Facilita| B[Mantenimiento]
        C[Jerarquía Clara] -->|Mejora| D[Organización]
        E[Comentarios] -->|Permite| F[Documentación]
    end
```

## 4.2 Ubicación del archivo de configuración

```mermaid
graph LR
    subgraph "Jerarquía de Configuración"
        A[config.default.yml] -->|Base| B[config.yml]
        B -->|Override| C[Configuración Runtime]
    end
```

Ubicación de archivos:

- `/config.default.yml`: Plantilla de configuración por defecto
- `/data/config/config.yml`: Configuración personalizada del sistema

## 4.3 Estructura general del archivo

```mermaid
graph TB
    subgraph "Estructura Principal"
        A[Configuración] --> B[server]
        A --> C[datos]
        A --> D[ca]
        A --> E[cert]

        B --> B1[IP y Puertos]
        B --> B2[Dominios]

        C --> C1[Información<br/>Institucional]

        D --> D1[root]
        D --> D2[intermediate]

        E --> E1[Políticas de<br/>Certificados]
    end
```

## 4.4 server: configuración de red y servicios

Basado en el archivo `InitialDeploy.sh` y la configuración por defecto:

```yaml
server:
  ip: 0.0.0.0
  http:
    domain: caurl.xyz
    port: 80
  ocsp:
    domain: caurl.xyz:8777/adss/ocsp
    port: 8777
```

```mermaid
graph LR
    subgraph "Configuración de Red"
        A[Server] -->|HTTP| B[Web Service]
        A -->|OCSP| C[Validación]
        B --> D[Puerto 80]
        C --> E[Puerto 8777]
    end
```

## 4.5 datos: información institucional

```yaml
datos:
  emailAddress: certificados@enext.ec
  notice1: El presente certificado es emitido en base a las políticas de seguridad de Lazzate Cia. Ltda.
  defaultCARoot: Root-CA1
  defaultCAIntermediate: Emisor_CA
```

```mermaid
mindmap
  root((Datos<br/>Institucionales))
    Email
      Contacto oficial
      Notificaciones
    Avisos Legales
      Políticas
      Términos
    CAs por Defecto
      Root CA
      CA Intermedia
```

## 4.6 ca: configuración de autoridades certificadoras

### 4.6.1 ca.root: configuración de la CA raíz

```yaml
ca:
  root:
    passphrase: "lazzate pki 2023 uio"
    days: 10950
    country: EC
    state: PICHINCHA
    locality: QUITO
    organization: "Lazzate Cia. Ltda."
    commonname: "Lazzate Root CA1"
    organizationalUnitName: "Ente de Certificacion"
    description: "Lazzate Ente de Certificacion Root CA1"
    emailAddress: "certificados@enext.ec"
    crl:
      url: "http://enex1.xyz/crl/lazzateCA1.crl"
      authorityInfoAccess: "http://enex1.xyz/root/root"
```

```mermaid
graph TB
    subgraph "Configuración Root CA"
        A[Datos Básicos] --> B[Validez<br/>10950 días]
        A --> C[Información<br/>Organizacional]
        A --> D[CRL]

        C --> E[País: EC]
        C --> F[Estado: PICHINCHA]
        C --> G[Ciudad: QUITO]

        D --> H[URL CRL]
        D --> I[Info Autoridad]
    end
```

### 4.6.2 ca.intermediate: configuración de la CA intermedia

```yaml
ca:
  intermediate:
    passphrase: "cert uio lazzate2024"
    days: 10950
    country: EC
    state: PICHINCHA
    locality: QUITO
    organization: "Lazzate Cia. Ltda."
    commonname: "Lazzate Emisor CA1"
    organizationalUnitName: "Ente de Certificacion"
    description: "Lazzate Emisor CA1"
    ocsp:
      passphrase: "12345"
      country: EC
      url: "http://enex1.xyz:2560/ocsp"
    crl:
      url: "http://enext1.xyz/crl/lazzateCA1.crl"
      authorityInfoAccess: "http://enext1.xyz:8777/adss/ocsp"
      authorityInfoAccess1: "http://enext1.xyz/certificados/emisores/ca1.cer"
```

## 4.7 cert: configuración de certificados de usuario final

Basado en `api/certificate.js` y la configuración por defecto:

```yaml
cert:
  lifetime_default: 1 # Duración por defecto en años
  lifetime_max: 2555 # Duración máxima en días
```

```mermaid
graph LR
    subgraph "Gestión de Certificados"
        A[Políticas] --> B[Duración Default]
        A --> C[Duración Máxima]
        A --> D[Validaciones]

        B --> E[1 año]
        C --> F[2555 días]
        D --> G[Restricciones]
    end
```

## 4.8 Ejemplo completo de estructura YML

```yaml
server:
  ip: 0.0.0.0
  http:
    domain: caurl.xyz
    port: 80
  ocsp:
    domain: caurl.xyz:8777/adss/ocsp
    port: 8777

datos:
  emailAddress: certificados@enext.ec
  notice1: El presente certificado es emitido en base a las políticas de seguridad de Lazzate Cia. Ltda.
  defaultCARoot: Root-CA1
  defaultCAIntermediate: Emisor_CA

ca:
  root:
    passphrase: "lazzate pki 2023 uio"
    days: 10950
    country: EC
    state: PICHINCHA
    locality: QUITO
    organization: "Lazzate Cia. Ltda."
    commonname: "Lazzate Root CA1"
    organizationalUnitName: "Ente de Certificacion"
    description: "Lazzate Ente de Certificacion Root CA1"
    emailAddress: "certificados@enext.ec"
    crl:
      url: "http://enex1.xyz/crl/lazzateCA1.crl"
      authorityInfoAccess: "http://enex1.xyz/root/root"

  intermediate:
    passphrase: "cert uio lazzate2024"
    days: 10950
    country: EC
    state: PICHINCHA
    locality: QUITO
    organization: "Lazzate Cia. Ltda."
    commonname: "Lazzate Emisor CA1"
    organizationalUnitName: "Ente de Certificacion"
    description: "Lazzate Emisor CA1"
    ocsp:
      passphrase: "12345"
      country: EC
      url: "http://enex1.xyz:2560/ocsp"
    crl:
      url: "http://enext1.xyz/crl/lazzateCA1.crl"
      authorityInfoAccess: "http://enext1.xyz:8777/adss/ocsp"
      authorityInfoAccess1: "http://enext1.xyz/certificados/emisores/ca1.cer"

cert:
  lifetime_default: 1
  lifetime_max: 2555
```

### Validaciones y Consideraciones de Seguridad

```mermaid
graph TB
    subgraph "Seguridad de Configuración"
        A[Validaciones] --> B[Sintaxis YAML]
        A --> C[Valores Requeridos]
        A --> D[Formato Datos]

        B --> E[Parser YAML]
        C --> F[Schema JSON]
        D --> G[Regex]

        H[Seguridad] --> I[Encriptación<br/>Passphrases]
        H --> J[Permisos<br/>Archivo]
        H --> K[Backup<br/>Configuración]
    end
```
