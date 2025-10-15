# 3. Estructura del Proyecto

## 3.1 Visión general del proyecto

```mermaid
graph TB
    subgraph "Estructura Principal del Proyecto"
        ROOT[PKICore] --> API[api/]
        ROOT --> DATA[data/]
        ROOT --> DOCS[documentacion/]
        ROOT --> PKI[pkitemplate/]
        ROOT --> TMP[tmp/]

        API --> AUTH[auth.js]
        API --> CA[ca.js]
        API --> CERT[certificate.js]
        API --> WAPP[whatsappAlert.js]

        DATA --> CONFIG[config/]
        DATA --> MYPKI[mypki/]

        MYPKI --> APICERT[apicert/]
        MYPKI --> INT[intermediate/]
        MYPKI --> ROOT2[root/]
    end
```

La estructura del proyecto está organizada siguiendo un patrón modular que separa claramente las diferentes responsabilidades del sistema.

## 3.2 Directorio bin/: punto de entrada del CLI

```mermaid
graph LR
    subgraph "CLI Entry Point"
        A[nodepkictl.js] -->|Parsea| B[Argumentos]
        B -->|Carga| C[Comandos]
        C -->|Ejecuta| D[Lógica]
    end
```

Análisis del archivo `nodepkictl.js`:

```javascript
// Estructura básica del CLI
├── Parseo de argumentos
├── Validación de comandos
├── Carga de módulos
└── Ejecución de comandos
```

## 3.3 Directorio config/: configuración del sistema

```mermaid
graph TB
    subgraph "Sistema de Configuración"
        A[config.default.yml] -->|Base| B[config.yml]
        B -->|Lee| C[Configuración Runtime]
        C -->|Valida| D[Schema]
        C -->|Aplica| E[Sistema]
    end
```

### Estructura de Configuración

```yaml
# Ejemplo de config.default.yml
ca:
  root:
    commonname: "Root CA"
    country: "ES"
    state: "Madrid"
  intermediate:
    commonname: "Intermediate CA"
    country: "ES"
    state: "Madrid"
server:
  port: 8080
  host: "localhost"
```

## 3.4 Directorio lib/: lógica del sistema

```mermaid
graph TB
    subgraph "Librería Principal"
        A[Core] --> B[CA]
        A --> C[Certificados]
        A --> D[CRL]
        A --> E[OCSP]

        B --> F[Gestión de Claves]
        C --> G[Emisión]
        C --> H[Revocación]
        D --> I[Actualización]
        E --> J[Validación]
    end
```

### Componentes Principales

- **CA Manager**: Gestión de autoridades certificadoras
- **Certificate Manager**: Manejo de certificados
- **CRL Manager**: Gestión de listas de revocación
- **OCSP Service**: Servicio de validación en línea

## 3.5 Directorio subcommands/: comandos de CLI

```mermaid
flowchart TB
    subgraph "Estructura de Comandos"
        CLI[CLI Principal] --> CMD1[Comando CA]
        CLI --> CMD2[Comando Cert]
        CLI --> CMD3[Comando CRL]
        CLI --> CMD4[Comando User]

        CMD1 --> SUB1[Init]
        CMD1 --> SUB2[Status]

        CMD2 --> SUB3[Issue]
        CMD2 --> SUB4[Revoke]

        CMD3 --> SUB5[Generate]
        CMD3 --> SUB6[Update]

        CMD4 --> SUB7[Add]
        CMD4 --> SUB8[Delete]
    end
```

## 3.6 Directorio test/: pruebas automatizadas

```mermaid
graph TB
    subgraph "Sistema de Pruebas"
        A[Test Runner] --> B[Unit Tests]
        A --> C[Integration Tests]
        A --> D[E2E Tests]

        B --> E[CA Tests]
        B --> F[Cert Tests]

        C --> G[API Tests]
        C --> H[CLI Tests]

        D --> I[Workflow Tests]
    end
```

### Estructura de Pruebas

```
test/
├── unit/
│   ├── ca.test.js
│   ├── cert.test.js
│   └── crl.test.js
├── integration/
│   ├── api.test.js
│   └── cli.test.js
└── e2e/
    └── workflow.test.js
```

## 3.7 Otros archivos del proyecto

```mermaid
graph LR
    subgraph "Archivos de Proyecto"
        A[package.json] --> B[Dependencias]
        A --> C[Scripts]
        D[README.md] --> E[Documentación]
        F[.gitignore] --> G[Exclusiones]
        H[LICENSE] --> I[Términos]
    end
```

### Archivos Principales

- `package.json`: Configuración del proyecto Node.js
- `README.md`: Documentación principal
- `.gitignore`: Control de versiones
- `LICENSE`: Licencia del proyecto

## 3.8 Flujo de ejecución

```mermaid
sequenceDiagram
    participant U as Usuario
    participant CLI as CLI
    participant CMD as Comando
    participant LIB as Librería
    participant FS as Sistema Archivos
    participant SSL as OpenSSL

    U->>CLI: Ejecuta comando
    CLI->>CMD: Procesa argumentos
    CMD->>LIB: Invoca función
    LIB->>FS: Lee configuración
    LIB->>SSL: Ejecuta operación
    SSL-->>LIB: Retorna resultado
    LIB-->>CMD: Procesa resultado
    CMD-->>CLI: Formatea salida
    CLI-->>U: Muestra resultado
```

### Ciclo de Vida de un Comando

1. **Entrada del Usuario**

   - Parsing de argumentos
   - Validación de entrada

2. **Procesamiento**

   - Carga de configuración
   - Ejecución de lógica
   - Operaciones criptográficas

3. **Salida**
   - Formato de resultados
   - Manejo de errores
   - Respuesta al usuario

### Flujos Específicos

```mermaid
graph TB
    subgraph "Flujos Principales"
        A[Emisión Cert.] --> B{Validación}
        B -->|OK| C[Genera CSR]
        B -->|Error| D[Falla]
        C --> E[Firma CA]
        E --> F[Entrega]

        G[Revocación] --> H{Verifica}
        H -->|OK| I[Actualiza CRL]
        H -->|Error| J[Falla]
        I --> K[Publica CRL]
    end
```
