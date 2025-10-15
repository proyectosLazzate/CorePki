# 2. Arquitectura General del Sistema

## 2.1 Componentes Principales de una Infraestructura PKI

### 2.1.1 Autoridad Certificadora (CA)

```mermaid
graph TB
    subgraph "Jerarquía CA"
        ROOT[Root CA<br/>Auto-firmada] -->|Firma| INT[CA Intermedia]
        INT -->|Emite| CERT1[Certificados<br/>Usuario Final]
        INT -->|Emite| CERT2[Certificados<br/>Servidor]
        INT -->|Emite| CERT3[Certificados<br/>Código]
    end

    subgraph "Componentes CA"
        CA[Autoridad<br/>Certificadora] -->|Gestiona| KEY[Claves Privadas]
        CA -->|Mantiene| DB[Base de Datos<br/>Certificados]
        CA -->|Publica| CRL[Lista de<br/>Revocación]
        CA -->|Procesa| CSR[Solicitudes<br/>de Firma]
    end
```

La Autoridad Certificadora es el componente central del sistema PKI, responsable de:

- Emisión de certificados
- Mantenimiento de la jerarquía de confianza
- Gestión del ciclo de vida de certificados
- Publicación de CRLs

### 2.1.2 Certificados Digitales

```mermaid
graph LR
    subgraph "Estructura Certificado X.509"
        A[Versión] --> B[Número Serie]
        B --> C[Algoritmo Firma]
        C --> D[Emisor]
        D --> E[Validez]
        E --> F[Sujeto]
        F --> G[Clave Pública]
        G --> H[Extensiones]
        H --> I[Firma CA]
    end
```

Los certificados digitales contienen:

- Información del titular
- Clave pública
- Firma digital de la CA
- Período de validez
- Extensiones y políticas

### 2.1.3 Claves Criptográficas

```mermaid
graph TB
    subgraph "Gestión de Claves"
        A[Generación<br/>de Claves] --> B[Almacenamiento<br/>Seguro]
        B --> C[Uso]
        C --> D[Backup]
        D --> E[Rotación]
        E --> F[Destrucción]
    end
```

Sistema de gestión de claves que incluye:

- Generación segura de pares de claves
- Protección de claves privadas
- Políticas de rotación
- Procedimientos de backup

### 2.1.4 CSR (Certificate Signing Request)

```mermaid
sequenceDiagram
    participant C as Cliente
    participant CSR as Certificate Request
    participant CA as Autoridad Certificadora

    C->>CSR: Genera par de claves
    C->>CSR: Incluye información del sujeto
    CSR->>CA: Envía solicitud
    CA->>CA: Valida solicitud
    CA->>CA: Firma certificado
    CA-->>C: Entrega certificado
```

### 2.1.5 CRL (Certificate Revocation List)

```mermaid
graph LR
    subgraph "Sistema CRL"
        A[Revocación<br/>Certificado] -->|Actualiza| B[Base de Datos<br/>Revocaciones]
        B -->|Genera| C[Nueva CRL]
        C -->|Publica| D[Punto de<br/>Distribución]
        D -->|Consultan| E[Clientes]
    end
```

## 2.2 Descripción General del Flujo de Trabajo

```mermaid
flowchart TB
    subgraph "Flujo Principal"
        A[Solicitud Cliente] -->|API/CLI| B{Validación}
        B -->|Válido| C[Procesamiento]
        B -->|Inválido| D[Error]
        C -->|OpenSSL| E[Operaciones<br/>Criptográficas]
        E -->|Éxito| F[Respuesta]
        E -->|Error| D
    end
```

## 2.3 Diagrama de Arquitectura

```mermaid
graph TB
    subgraph "Capa de Interfaz"
        CLI[CLI nodepki.js]
        API[API REST]
    end

    subgraph "Capa de Aplicación"
        COMMANDS[Módulos de<br/>Comandos]
        BUSINESS[Lógica de<br/>Negocio]
        CONFIG[Configuración]
    end

    subgraph "Capa de Servicios"
        CRYPTO[OpenSSL]
        FS[Sistema de<br/>Archivos]
        DB[Base de Datos]
    end

    CLI --> COMMANDS
    API --> BUSINESS
    COMMANDS --> BUSINESS
    BUSINESS --> CRYPTO
    BUSINESS --> FS
    BUSINESS --> DB
    BUSINESS --> CONFIG
```

## 2.4 Interacción entre los Componentes del Sistema

### 2.4.1 Interfaz de Línea de Comandos (bin/nodepki.js)

```mermaid
sequenceDiagram
    participant U as Usuario
    participant CLI as nodepki.js
    participant CMD as Módulos Comando
    participant LIB as Lib Core

    U->>CLI: Ejecuta comando
    CLI->>CMD: Parsea argumentos
    CMD->>LIB: Invoca funciones
    LIB-->>CMD: Resultado
    CMD-->>CLI: Formatea salida
    CLI-->>U: Muestra resultado
```

### 2.4.2 Módulos de Comandos (subcommands/)

```mermaid
graph LR
    subgraph "Estructura de Comandos"
        A[Parser CLI] -->|Delega a| B[Módulos<br/>Comando]
        B -->|Implementa| C[Lógica<br/>Específica]
        C -->|Usa| D[Librería Core]
    end
```

### 2.4.3 Lógica de Negocio (lib/)

```mermaid
graph TB
    subgraph "Core Library"
        A[Gestión CA] --> E[OpenSSL]
        B[Gestión Cert.] --> E
        C[Validación] --> E
        D[Utilidades] --> E
    end
```

### 2.4.4 Backend Criptográfico (OpenSSL)

```mermaid
graph LR
    subgraph "Integración OpenSSL"
        A[Wrapper Node.js] -->|Ejecuta| B[Comandos<br/>OpenSSL]
        B -->|Lee| C[Configuración]
        B -->|Escribe| D[Archivos]
    end
```

### 2.4.5 Sistema de Archivos

```mermaid
graph TB
    subgraph "Estructura de Archivos"
        A[Certificados] --> D[/data/certs/]
        B[Claves] --> E[/data/private/]
        C[CRLs] --> F[/data/crl/]
    end
```

## 2.5 Consideraciones de Diseño

Las principales consideraciones de diseño incluyen:

1. **Seguridad**

   - Aislamiento de componentes críticos
   - Gestión segura de claves privadas
   - Validación exhaustiva de entrada

2. **Mantenibilidad**

   - Arquitectura modular
   - Separación clara de responsabilidades
   - Configuración centralizada

3. **Extensibilidad**
   - Diseño basado en plugins
   - APIs bien definidas
   - Hooks para personalización

## 2.6 Escalabilidad y Limitaciones Arquitectónicas

### Escalabilidad

```mermaid
graph TB
    subgraph "Capacidades de Escalado"
        A[Horizontal] -->|Múltiples| B[Instancias CA]
        C[Vertical] -->|Mejora| D[Recursos<br/>Sistema]
        E[Distribución] -->|Balance| F[Carga]
    end
```

### Limitaciones

1. **Técnicas**

   - Dependencia de un solo backend criptográfico
   - Operaciones síncronas en crítica
   - Limitaciones de E/S en sistema de archivos

2. **Operativas**

   - Necesidad de backups manuales
   - Gestión manual de claves
   - Configuración compleja

3. **Escalabilidad**
   - Límites en procesamiento paralelo
   - Restricciones de almacenamiento
   - Sobrecarga en operaciones masivas
