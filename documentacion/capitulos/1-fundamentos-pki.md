# 1. Fundamentos PKI

## 1.1 ¿Qué es una Infraestructura de Clave Pública (PKI)?

Una Infraestructura de Clave Pública (PKI) es un conjunto de roles, políticas, hardware, software y procedimientos necesarios para crear, gestionar, distribuir, usar, almacenar y revocar certificados digitales.

```mermaid
graph TB
    subgraph "Componentes Básicos PKI"
        CA[Autoridad Certificadora<br/>CA] --> RA[Autoridad de Registro<br/>RA]
        CA --> VA[Autoridad de Validación<br/>VA]
        CA --> CERT[Certificados<br/>Digitales]
        VA --> CRL[Lista de Revocación<br/>CRL]
        VA --> OCSP[Servicio OCSP]
    end

    subgraph "Servicios PKI"
        CERT --> AUT[Autenticación]
        CERT --> FIRM[Firma Digital]
        CERT --> CIFR[Cifrado]
    end
```

## 1.2 Objetivo de este Proyecto

PKICore tiene como objetivo principal proporcionar una solución moderna y flexible para la gestión de certificados digitales, enfocándose en:

```mermaid
mindmap
  root((PKICore))
    Automatización
      Emisión automática
      Renovación programada
      Revocación inmediata
    Seguridad
      Cifrado robusto
      Validación continua
      Auditoría completa
    Integración
      API REST
      Webhooks
      Notificaciones
    Gestión
      Ciclo de vida
      Políticas
      Monitoreo
```

## 1.3 Tecnologías

PKICore se construye sobre un stack tecnológico moderno y probado:

```mermaid
graph LR
    subgraph "Backend"
        A[Node.js] --> B[Express]
        B --> C[OpenSSL]
    end

    subgraph "Seguridad"
        C --> D[Certificados X.509]
        C --> E[CRL/OCSP]
    end

    subgraph "Integración"
        B --> F[REST API]
        B --> G[WebHooks]
    end

    subgraph "Almacenamiento"
        B --> H[File System]
        B --> I[Base de Datos]
    end
```

## 1.4 Casos de Uso del Sistema

```mermaid
graph TB
    subgraph "Casos de Uso Principales"
        A[Emisión de Certificados] --> AA[SSL/TLS]
        A --> AB[Firma de Código]
        A --> AC[Autenticación Cliente]

        B[Gestión de CA] --> BA[Root CA]
        B --> BB[Intermediate CA]

        C[Validación] --> CA[OCSP]
        C --> CB[CRL]

        D[Administración] --> DA[Usuarios]
        D --> DB[Políticas]
        D --> DC[Auditoría]
    end
```

## 1.5 Público Objetivo de esta Documentación

Esta documentación está dirigida a:

1. **Administradores de Sistemas**

   - Encargados de despliegue y mantenimiento
   - Gestores de infraestructura

2. **Desarrolladores**

   - Integradores de API
   - Desarrolladores de extensiones

3. **Oficiales de Seguridad**
   - Auditores de seguridad
   - Responsables de cumplimiento

## 1.6 Principales Capacidades

```mermaid
graph TB
    subgraph "Capacidades Core"
        A[Gestión de CA] --> AA[Jerarquía de CA]
        A --> AB[Políticas de Certificados]

        B[Gestión de Certificados] --> BA[Emisión]
        B --> BB[Renovación]
        B --> BC[Revocación]

        C[Validación] --> CA[Tiempo Real]
        C --> CB[Histórico]

        D[Seguridad] --> DA[Auditoría]
        D --> DB[Control de Acceso]
        D --> DC[Cifrado]
    end
```

## 1.7 ¿Qué NO es core-pki?

PKICore **no** es:

1. Un sistema de gestión de identidades (IAM)
2. Una solución de firma digital end-to-end
3. Un sistema de almacenamiento de claves (HSM)
4. Una solución de cifrado de archivos
5. Un sistema de autenticación completo

## 1.8 Ventajas y Limitaciones

### Ventajas

```mermaid
graph LR
    subgraph "Ventajas"
        A[Automatización] --> AA[Reducción de Errores]
        A --> AB[Mayor Eficiencia]

        B[Flexibilidad] --> BA[API REST]
        B --> BB[Configuración Extensible]

        C[Seguridad] --> CA[Auditoría Completa]
        C --> CB[Validación en Tiempo Real]
    end
```

### Limitaciones

1. **Técnicas**

   - Dependencia de OpenSSL
   - Requisitos de sistema específicos
   - Limitaciones de rendimiento en alta concurrencia

2. **Operativas**

   - Requiere conocimiento técnico para configuración
   - Necesita mantenimiento regular
   - Backup manual de claves críticas

3. **Funcionales**
   - No incluye interfaz gráfica
   - Limitaciones en personalización de certificados
   - Sin soporte nativo para HSM
