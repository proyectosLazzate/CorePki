# 6. Inicialización de la Infraestructura PKI

## 6.1 ¿Qué es una CA y por qué se necesita?

```mermaid
mindmap
  root((Autoridad<br/>Certificadora))
    Emisión
      Certificados digitales
      Firma digital
      Validación de identidad
    Gestión
      Ciclo de vida
      Revocación
      Renovación
    Confianza
      Jerarquía de confianza
      Validación
      Seguridad
```

Una Autoridad Certificadora (CA) es una entidad de confianza responsable de emitir y gestionar certificados digitales. Su importancia radica en:

1. **Establecimiento de Confianza**

   - Validación de identidades
   - Firma digital de certificados
   - Gestión de revocaciones

2. **Jerarquía de Seguridad**
   - CA Raíz como ancla de confianza
   - CAs Intermedias para operaciones diarias
   - Protección de claves privadas

## 6.2 Requisitos previos

```mermaid
graph TB
    subgraph "Requisitos"
        A[OpenSSL 3.0.2+] --> B[Configurado]
        C[Configuración] --> D[config.yml]
        E[Permisos] --> F[Directorios]
        G[Seguridad] --> H[Backups]
    end
```

Checklist de requisitos:

- [ ] OpenSSL 3.0.2 o superior instalado
- [ ] Configuración en `config.yml` completada
- [ ] Directorios con permisos adecuados
- [ ] Sistema de backup configurado
- [ ] Políticas de seguridad definidas

## 6.3 Comando de inicialización

```mermaid
sequenceDiagram
    participant A as Admin
    participant CLI as nodepki
    participant CA as Sistema CA

    A->>CLI: Ejecuta comando init
    CLI->>CA: Verifica requisitos
    CA-->>CLI: Confirmación
    CLI->>CA: Genera CA Raíz
    CA-->>CLI: CA Raíz creada
    CLI->>CA: Genera CA Intermedia
    CA-->>CLI: CA Intermedia creada
    CLI-->>A: Setup completado
```

Comandos de inicialización:

```bash
# Inicializar la estructura PKI
sudo npm start

# Crear usuario administrativo
sudo node nodepkictl.js useradd --username admin --password secure_password

# Iniciar el servicio
sudo npm run start:pm2
```

## 6.4 Inicialización de la CA raíz

```mermaid
graph TB
    subgraph "Proceso CA Raíz"
        A[Generar Clave<br/>Privada] --> B[Crear CSR]
        B --> C[Auto-firmar<br/>Certificado]
        C --> D[Configurar CRL]
        D --> E[Verificar]
    end
```

### Proceso de creación de CA Raíz

1. **Generación de clave privada**

   ```bash
   openssl genrsa -aes256 -out /data/mypki/root/myRoot.key 4096
   ```

2. **Creación y firma del certificado raíz**
   ```bash
   openssl req -config /data/mypki/root/openssl.cnf -key myRoot.key -new -x509 -days 10950 -sha256 -extensions v3_ca -out Lazzate_Root_CA1.cer
   ```

## 6.5 Inicialización de la CA intermedia

```mermaid
graph TB
    subgraph "Proceso CA Intermedia"
        A[Generar Clave] --> B[Crear CSR]
        B --> C[Firma por CA Raíz]
        C --> D[Configurar OCSP]
        D --> E[Configurar CRL]
        E --> F[Verificar Cadena]
    end
```

### Proceso de creación de CA Intermedia

1. **Generación de clave privada**

   ```bash
   openssl genrsa -aes256 -out /data/mypki/intermediate/myIssuing.key 4096
   ```

2. **Creación de CSR**

   ```bash
   openssl req -config /data/mypki/intermediate/openssl.cnf -new -sha256 -key myIssuing.key -out myIssuing.csr
   ```

3. **Firma por CA Raíz**
   ```bash
   openssl ca -config /data/mypki/root/openssl.cnf -extensions v3_intermediate_ca -days 10950 -notext -md sha256 -in myIssuing.csr -out Emisor_CA.cer
   ```

## 6.6 Estructura final del sistema de archivos

```mermaid
graph TB
    subgraph "Estructura PKI"
        ROOT[/data/mypki/] --> A[root/]
        ROOT --> B[intermediate/]
        ROOT --> C[apicert/]

        A --> A1[myRoot.key]
        A --> A2[Lazzate_Root_CA1.cer]
        A --> A3[openssl.cnf]

        B --> B1[myIssuing.key]
        B --> B2[Emisor_CA.cer]
        B --> B3[openssl.cnf]
        B --> B4[crl/]
        B --> B5[ocsp/]

        C --> C1[openssl.cnf]
    end
```

## 6.7 Buenas prácticas

```mermaid
mindmap
  root((Buenas<br/>Prácticas))
    Seguridad
      Protección claves
      Control acceso
      Auditoría
    Operación
      Backups regulares
      Monitoreo
      Documentación
    Mantenimiento
      Actualizaciones
      Renovación
      Limpieza
```

1. **Seguridad**

   - Almacenar claves privadas de forma segura
   - Implementar control de acceso estricto
   - Mantener registros de auditoría

2. **Operación**

   - Realizar backups regulares
   - Monitorear el sistema
   - Mantener documentación actualizada

3. **Mantenimiento**
   - Actualizar software regularmente
   - Renovar certificados a tiempo
   - Limpiar CRLs obsoletas

## 6.8 Comprobación final

```mermaid
flowchart TB
    subgraph "Verificación"
        A[Verificar CA Raíz] --> B{Válido?}
        B -->|Sí| C[Verificar CA Intermedia]
        B -->|No| D[Revisar Logs]
        C --> E{Válido?}
        E -->|Sí| F[Verificar CRL/OCSP]
        E -->|No| D
        F --> G{Servicios OK?}
        G -->|Sí| H[Sistema Listo]
        G -->|No| I[Corregir Servicios]
    end
```

### Lista de verificación final

1. **Verificación de CAs**

   ```bash
   # Verificar CA Raíz
   openssl x509 -in /data/mypki/root/Lazzate_Root_CA1.cer -text -noout

   # Verificar CA Intermedia
   openssl verify -CAfile /data/mypki/root/Lazzate_Root_CA1.cer /data/mypki/intermediate/Emisor_CA.cer
   ```

2. **Verificación de servicios**

   ```bash
   # Verificar OCSP
   openssl ocsp -CAfile /data/mypki/root/Lazzate_Root_CA1.cer -url http://enex1.xyz:2560/ocsp

   # Verificar CRL
   openssl crl -in /data/mypki/intermediate/crl/crl.pem -text -noout
   ```

3. **Verificación de permisos**
   ```bash
   # Verificar permisos de archivos críticos
   ls -la /data/mypki/root/myRoot.key
   ls -la /data/mypki/intermediate/myIssuing.key
   ```

### Estado final esperado

- CA Raíz operativa y segura
- CA Intermedia configurada y firmada
- Servicios CRL y OCSP funcionando
- Permisos correctamente configurados
- Backups implementados
- Monitoreo activo
