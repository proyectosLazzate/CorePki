# 8. Revocación de Certificados y Listas CRL

## 8.1 ¿Qué es la revocación?

```mermaid
mindmap
  root((Revocación))
    Definición
      Invalidación de certificado
      Antes de expiración
      Inmediato efecto
    Razones
      Compromiso de clave
      Cambio de información
      Cese de operación
      Reemplazo
    Efectos
      Certificado inválido
      No usable
      Requiere reemplazo
```

La revocación es el proceso de invalidar un certificado digital antes de su fecha de expiración natural, haciendo que no sea confiable para su uso futuro.

## 8.2 ¿Qué es una CRL?

```mermaid
graph TB
    subgraph "Certificate Revocation List"
        A[Lista de Revocación] --> B[Certificados Revocados]
        B --> C[Número Serie]
        B --> D[Fecha Revocación]
        B --> E[Razón]

        F[Metadatos] --> G[Emisor]
        F --> H[Validez]
        F --> I[Siguiente Actualización]
    end
```

Una CRL (Certificate Revocation List) es un documento firmado por la CA que contiene una lista de todos los certificados revocados que aún no han expirado.

## 8.3 Flujo general de revocación

```mermaid
sequenceDiagram
    participant U as Usuario
    participant S as Sistema PKI
    participant CA as CA
    participant CRL as CRL

    U->>S: Solicita revocación
    S->>S: Valida solicitud
    S->>CA: Procesa revocación
    CA->>CA: Revoca certificado
    CA->>CRL: Actualiza CRL
    CRL->>CRL: Genera nueva CRL
    S-->>U: Confirma revocación
```

## 8.4 Comando para revocar un certificado

```javascript
// Ejemplo de código de revocación desde api/certificate.js
certificate.revoke = function (req, res) {
  // Validar solicitud
  validator.validate(req.body, schema).then(function () {
    // Revocar certificado
    exec(
      "openssl ca -config " +
        config +
        " -revoke " +
        cert +
        " -crl_reason " +
        reason,
      function (error, stdout, stderr) {
        if (!error) {
          // Actualizar CRL
          updateCRL();
          // Notificar éxito
          respond({ success: true }, res);
        }
      }
    );
  });
};
```

## 8.5 Ubicación de la CRL

```mermaid
graph LR
    subgraph "Distribución CRL"
        A[CA] --> B[Genera CRL]
        B --> C[Almacena Local]
        B --> D[Publica HTTP]

        C --> E[/data/mypki/intermediate/crl/]
        D --> F[URL Pública]
    end
```

Configuración en `config.yml`:

```yaml
ca:
  intermediate:
    crl:
      url: "http://enext1.xyz/crl/lazzateCA1.crl"
```

## 8.6 Formato de la CRL

```mermaid
graph TB
    subgraph "Estructura CRL"
        A[Encabezado] --> B[Versión]
        A --> C[Algoritmo]
        A --> D[Emisor]

        E[Contenido] --> F[Fecha Emisión]
        E --> G[Próxima Actualización]
        E --> H[Certificados Revocados]

        I[Entrada Revocación] --> J[Número Serie]
        I --> K[Fecha Revocación]
        I --> L[Razón]
    end
```

## 8.7 Validación de certificados contra la CRL

```mermaid
flowchart TB
    subgraph "Proceso de Validación"
        A[Recibir Cert] --> B{Verificar Firma}
        B -->|OK| C{Buscar en CRL}
        B -->|Error| D[Rechazar]
        C -->|No encontrado| E[Aceptar]
        C -->|Encontrado| D
    end
```

### Comando de validación:

```bash
# Verificar certificado contra CRL
openssl verify -CAfile ca-chain.pem -crl_check -crl_download cert.pem
```

## 8.8 Regeneración manual de la CRL

```mermaid
sequenceDiagram
    participant A as Admin
    participant S as Sistema
    participant CA as CA
    participant CRL as CRL

    A->>S: Solicita regeneración
    S->>CA: Ejecuta comando
    CA->>CRL: Genera nueva CRL
    CRL-->>S: CRL actualizada
    S-->>A: Confirma actualización
```

### Comando de regeneración:

```javascript
// Desde crl.js
createCRL: function() {
    return new Promise(function(resolve, reject) {
        exec('openssl ca -config ' + config + ' -gencrl -out ' + crlPath,
            function(error, stdout, stderr) {
                if (!error) {
                    resolve();
                } else {
                    reject(error);
                }
            });
    });
}
```

## 8.9 Tiempos de validez de la CRL

```mermaid
graph LR
    subgraph "Ciclo de Vida CRL"
        A[Generación] --> B[Validez]
        B --> C[Próxima Actualización]
        C --> D[Renovación]
        D --> A
    end
```

En el servidor:

```javascript
// Configuración de intervalo de actualización
var crlrenewint = 1000 * 60 * 60 * 24; // 24h
setInterval(crl.createCRL, crlrenewint);
```

## 8.10 Consideraciones de seguridad

```mermaid
mindmap
  root((Seguridad))
    Integridad
      Firma digital
      Verificación
      Timestamp
    Disponibilidad
      Alta disponibilidad
      Réplicas
      Backup
    Acceso
      Control
      Auditoría
      Monitoreo
```

## 8.11 Buenas prácticas

```mermaid
graph TB
    subgraph "Mejores Prácticas"
        A[Operación] --> A1[Actualización regular]
        A --> A2[Monitoreo]
        A --> A3[Backup]

        B[Seguridad] --> B1[Control acceso]
        B --> B2[Auditoría]
        B --> B3[Verificación]

        C[Gestión] --> C1[Documentación]
        C --> C2[Procedimientos]
        C --> C3[Emergencias]
    end
```

## 8.12 Casos de uso comunes

```mermaid
graph LR
    subgraph "Casos de Revocación"
        A[Compromiso] --> A1[Clave comprometida]
        A --> A2[Robo dispositivo]

        B[Cambios] --> B1[Información usuario]
        B --> B2[Afiliación]

        C[Operativos] --> C1[Cese operación]
        C --> C2[Reemplazo cert]
    end
```

### Escenarios comunes:

1. **Seguridad**

   - Compromiso de clave privada
   - Robo de dispositivo
   - Sospecha de compromiso

2. **Administrativos**

   - Cambio de información
   - Cese de operaciones
   - Cambio de afiliación

3. **Técnicos**
   - Actualización de algoritmos
   - Reemplazo de certificados
   - Errores en emisión
