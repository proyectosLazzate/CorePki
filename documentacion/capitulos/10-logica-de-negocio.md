# Capítulo 10: Internals — Lógica del Código

## 10.1 Arquitectura general del sistema

La arquitectura del sistema PKICore está diseñada siguiendo principios de modularidad y separación de responsabilidades. El sistema se divide en varios módulos principales:

```mermaid
graph TB
    A[Cliente CLI] --> B[bin/]
    B --> C[lib/]
    C --> D[ca/]
    C --> E[client/]
    C --> F[openssl/]
    B --> G[subcommands/]
    C --> H[config.yml]
    F --> I[OpenSSL]
```

## 10.2 Módulo para punto de entrada del CLI

El punto de entrada del sistema se encuentra en `nodepkictl.js`, que actúa como el CLI principal. Este módulo:

- Parsea los argumentos de la línea de comandos
- Carga la configuración del sistema
- Direcciona los comandos a los subcomandos apropiados
- Maneja errores globales

## 10.3 Módulo para lógica de negocio

### 10.3.1 Lógica de la Autoridad Certificadora

Este módulo implementa la lógica core de la CA, incluyendo:

- Generación de claves RSA
- Firma de certificados
- Gestión de CRLs
- Validación de certificados
- Interfaz con la base de datos de certificados

### 10.3.2 Gestión de clientes

Maneja las operaciones relacionadas con los clientes:

- Registro de nuevos clientes
- Validación de solicitudes
- Gestión de perfiles de certificados
- Comunicación API REST

### 10.3.3 interfaz con OpenSSL

Proporciona una capa de abstracción sobre OpenSSL:

- Generación de comandos OpenSSL
- Parsing de salidas
- Manejo de errores específicos de OpenSSL
- Gestión de archivos de configuración

### 10.3.4 index.js: módulo agregador

Actúa como punto de entrada para la API de la biblioteca, exportando:

- Clases principales
- Funciones utilitarias
- Constantes del sistema

## 10.4 Carga del archivo de configuración YAML

El sistema utiliza archivos YAML para su configuración:

```mermaid
sequenceDiagram
    participant CLI
    participant Config
    participant FileSystem

    CLI->>Config: Solicita configuración
    Config->>FileSystem: Lee config.yml
    FileSystem-->>Config: Datos YAML
    Config->>Config: Valida esquema
    Config->>Config: Aplica defaults
    Config-->>CLI: Configuración procesada
```

## 10.5 Generación dinámica de archivos .cnf

El sistema genera dinámicamente los archivos de configuración de OpenSSL:

1. Lee las plantillas desde `/pkitemplate`
2. Sustituye variables con valores de configuración
3. Valida la sintaxis del archivo resultante
4. Guarda en la ubicación apropiada

## 10.6 Ejecución de comandos OpenSSL

La interacción con OpenSSL se maneja de forma robusta:

```mermaid
sequenceDiagram
    participant App
    participant OpenSSLWrapper
    participant System
    participant OpenSSL

    App->>OpenSSLWrapper: Solicita operación
    OpenSSLWrapper->>OpenSSLWrapper: Construye comando
    OpenSSLWrapper->>System: Ejecuta proceso
    System->>OpenSSL: Invoca OpenSSL
    OpenSSL-->>System: Resultado
    System-->>OpenSSLWrapper: Output
    OpenSSLWrapper->>OpenSSLWrapper: Procesa resultado
    OpenSSLWrapper-->>App: Retorna resultado
```

## 10.7 Flujo de ejecución completo (ejemplo: emisión de certificado)

Ejemplo del flujo completo para emitir un certificado:

```mermaid
sequenceDiagram
    participant CLI
    participant CA
    participant OpenSSL
    participant FileSystem

    CLI->>CA: issue-cert comando
    CA->>CA: Valida solicitud
    CA->>FileSystem: Lee configuración
    CA->>OpenSSL: Genera clave privada
    OpenSSL-->>CA: Clave generada
    CA->>OpenSSL: Genera CSR
    OpenSSL-->>CA: CSR generado
    CA->>OpenSSL: Firma certificado
    OpenSSL-->>CA: Certificado firmado
    CA->>FileSystem: Guarda certificado
    CA-->>CLI: Retorna resultado
```

## 10.8 Buenas prácticas de desarrollo

El proyecto sigue estas prácticas de desarrollo:

1. **Modularidad**

   - Separación clara de responsabilidades
   - Interfaces bien definidas
   - Bajo acoplamiento entre módulos

2. **Manejo de errores**

   - Errores tipados
   - Logging consistente
   - Rollback en caso de fallos

3. **Testing**

   - Tests unitarios para cada módulo
   - Tests de integración
   - Mocks para OpenSSL

4. **Documentación**
   - JSDoc en el código
   - README por módulo
   - Ejemplos de uso

## 10.9 Posibilidades de extensión

El sistema puede extenderse en varias direcciones:

1. **Nuevos tipos de certificados**

   - Implementar nuevos perfiles
   - Agregar validaciones específicas
   - Personalizar formatos de salida

2. **Integraciones adicionales**

   - Servicios de directorio
   - HSMs
   - Sistemas de logging externos

3. **Funcionalidades avanzadas**

   - Automatización de renovaciones
   - Backup y recuperación
   - Replicación de CA

4. **Mejoras de interfaz**
   - GUI web
   - API REST más completa
   - Webhooks para eventos
