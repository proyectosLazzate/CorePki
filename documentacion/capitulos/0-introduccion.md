# 0. Introducción

## 0.1 Estructura General

PKICore es una infraestructura de clave pública (PKI) moderna implementada en Node.js, diseñada para proporcionar servicios de certificación digital robustos y seguros. La estructura del sistema está diseñada para maximizar la seguridad, mantenibilidad y escalabilidad.

```mermaid
graph TB
    A[PKICore Sistema] --> B[CA Raíz]
    A --> C[CA Intermedia]
    A --> D[API REST]
    A --> E[Gestión de Certificados]

    B --> F[Generación de Claves]
    B --> G[Firma de CA Intermedia]

    C --> H[Emisión de Certificados]
    C --> I[Revocación]
    C --> J[CRL]

    D --> K[Endpoints de Servicio]
    D --> L[Autenticación]

    E --> M[Base de Datos]
    E --> N[Validación]
    E --> O[Almacenamiento]
```

## 0.2 Objetivo General del Proyecto

El objetivo principal de PKICore es proporcionar una solución completa y segura para la gestión de certificados digitales, ofreciendo:

- Emisión automatizada de certificados X.509
- Gestión del ciclo de vida completo de certificados
- Interfaz REST API para integración
- Sistema de revocación robusto (CRL y OCSP)
- Auditoría y trazabilidad de operaciones

## 0.3 Componentes Principales

```mermaid
graph LR
    A[API REST] --> B[Gestor de CA]
    B --> C[OpenSSL]
    A --> D[Gestor de Certificados]
    D --> C
    A --> E[Sistema de Autenticación]
    D --> F[Base de Datos]
    B --> G[Sistema de Logs]
```

Los componentes principales del sistema incluyen:

1. **API REST**: Interface principal para todas las operaciones
2. **Gestor de CA**: Maneja las operaciones de la Autoridad Certificadora
3. **OpenSSL**: Motor criptográfico subyacente
4. **Gestor de Certificados**: Administra el ciclo de vida de certificados
5. **Sistema de Autenticación**: Controla acceso y permisos
6. **Base de Datos**: Almacena metadatos de certificados
7. **Sistema de Logs**: Registra todas las operaciones

## 0.4 Flujo de Funcionamiento

### 0.4.1 Inicialización de la CA

```mermaid
sequenceDiagram
    participant A as Administrador
    participant S as Sistema
    participant O as OpenSSL

    A->>S: Iniciar Setup CA
    S->>O: Generar Par de Claves Root
    O-->>S: Claves Generadas
    S->>O: Generar Certificado Root
    O-->>S: Certificado Root
    S->>O: Generar Par de Claves Intermediate
    O-->>S: Claves Generadas
    S->>O: Generar CSR Intermediate
    O-->>S: CSR Generated
    S->>O: Firmar CSR con Root
    O-->>S: Certificado Intermediate
    S-->>A: Setup Completado
```

### 0.4.2 Inicialización de Cliente

```mermaid
sequenceDiagram
    participant C as Cliente
    participant A as API
    participant D as DB

    C->>A: Registrar Cliente
    A->>D: Validar Credenciales
    D-->>A: Confirmación
    A->>D: Almacenar Cliente
    A-->>C: Credenciales API
```

### 0.4.3 Emisión de Certificado al Cliente

```mermaid
sequenceDiagram
    participant C as Cliente
    participant A as API
    participant CA as CA Intermedia
    participant D as DB

    C->>A: Solicitar Certificado + CSR
    A->>D: Validar Cliente
    D-->>A: OK
    A->>CA: Procesar CSR
    CA->>CA: Validar CSR
    CA->>CA: Firmar Certificado
    CA-->>A: Certificado Firmado
    A->>D: Registrar Certificado
    A-->>C: Entregar Certificado
```

### 0.4.4 Revocación de Certificado

```mermaid
sequenceDiagram
    participant C as Cliente
    participant A as API
    participant CA as CA Intermedia
    participant CRL as CRL System

    C->>A: Solicitar Revocación
    A->>CA: Validar Certificado
    CA-->>A: OK
    A->>CA: Revocar Certificado
    CA->>CRL: Actualizar CRL
    CRL-->>CA: CRL Actualizada
    A-->>C: Confirmación
```

## 0.5 Núcleo Principal del Sistema PKI

### 0.5.1 Configuración Centralizada

El sistema utiliza un sistema de configuración centralizado basado en YAML que permite:

- Configuración de CA
- Políticas de certificados
- Parámetros de seguridad
- Configuración de API

### 0.5.2 Interfaz con OpenSSL

La integración con OpenSSL se realiza mediante:

- Wrappers Node.js para comandos OpenSSL
- Validación de parámetros
- Gestión de errores
- Logging de operaciones

### 0.5.3 Lógica de Negocio

La lógica de negocio está implementada en módulos especializados:

- Validación de solicitudes
- Gestión de certificados
- Control de acceso
- Auditoría

### 0.5.4 Ventajas de este Enfoque

1. **Seguridad**

   - Separación clara de responsabilidades
   - Validación en múltiples niveles
   - Auditoría completa

2. **Mantenibilidad**

   - Código modular
   - Configuración centralizada
   - Logs detallados

3. **Escalabilidad**
   - Arquitectura REST
   - Base de datos independiente
   - Posibilidad de clusterización
