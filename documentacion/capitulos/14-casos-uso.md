# Capítulo 14: Casos de Uso - Firmas Electrónicas PKCS12 en Ecuador

## 14.1 Marco Regulatorio Ecuatoriano

### 14.1.1 Ley de Comercio Electrónico

La implementación cumple con:

- Ley de Comercio Electrónico, Firmas Electrónicas y Mensajes de Datos
- Reglamentos del CONATEL
- Normativas de la ARCOTEL

### 14.1.2 Requisitos Técnicos

Especificaciones técnicas según normativa:

```yaml
certificate_requirements:
  key_size: 4096
  hash_algorithm: SHA-256
  validity_period: 2 years
  token_type: PKCS12
  extensions:
    - keyUsage:
        critical: true
        values:
          - digitalSignature
          - nonRepudiation
    - extKeyUsage:
        critical: false
        values:
          - clientAuth
          - emailProtection
```

## 14.2 Casos de Uso Principales

### 14.2.1 Firma de Documentos PDF

```mermaid
sequenceDiagram
    participant Usuario
    participant Sistema
    participant PKCS12
    participant PDF

    Usuario->>Sistema: Selecciona documento
    Sistema->>PKCS12: Solicita firma
    PKCS12->>Sistema: Firma hash
    Sistema->>PDF: Inserta firma
    PDF->>Sistema: Documento firmado
    Sistema->>Usuario: Entrega documento
```

### 14.2.2 Firma de Facturas Electrónicas

Proceso de firmado RIDE:

```javascript
async function firmarComprobanteElectronico(ride, certificado) {
  const firma = {
    ubicacionFirma: "//ns2:factura/ds:Signature",
    politicaFirma: "http://www.sri.gob.ec/politica-firma",
    algoritmoHash: "SHA-256",
    formatoXades: "XAdES-BES",
  };

  return await signXML(ride, certificado, firma);
}
```

### 14.2.3 Firma de Trámites Gubernamentales

```mermaid
graph TB
    A[Usuario] --> B[Portal Gobierno]
    B --> C{Tipo Trámite}
    C -->|SRI| D[Facturas]
    C -->|Registro Civil| E[Documentos]
    C -->|Superintendencias| F[Informes]
    D --> G[Firma PKCS12]
    E --> G
    F --> G
    G --> H[Validación]
    H --> I[Registro]
```

## 14.3 Integración con Sistemas Nacionales

### 14.3.1 Sistema de Rentas Internas (SRI)

Configuración para facturación electrónica:

```yaml
sri_integration:
  ambiente: produccion
  wsdl: https://cel.sri.gob.ec/comprobantes-electronicos-ws/
  schema: 1.0.0
  validaciones:
    - firma_electronica
    - ruc_emisor
    - clave_acceso
```

### 14.3.2 Banco Central del Ecuador (BCE)

Integración con ECIBCE:

```javascript
class ECIBCEIntegration {
  async validarFirma(documento) {
    const validacion = {
      tipo: "PKCS12",
      politica: "BCE-CP-CPS",
      timestamp: true,
      ocsp: true,
    };

    return await this.validateSignature(documento, validacion);
  }
}
```

## 14.4 Escenarios de Implementación

### 14.4.1 Firma Masiva de Documentos

```mermaid
graph LR
    A[Lote Documentos] --> B[Cola Proceso]
    B --> C[Servicio Firma]
    C --> D[PKCS12]
    D --> E[Documentos Firmados]
    E --> F[Registro]
    F --> G[Notificación]
```

### 14.4.2 Validación en Línea

Sistema de validación:

```javascript
class ValidadorFirma {
  async validar(firma) {
    const resultado = {
      // Validaciones específicas Ecuador
      identidadFirmante: await this.validarIdentidad(),
      estadoCertificado: await this.consultarOCSP(),
      selloTiempo: await this.validarTSA(),
      cumplimientoNormativa: await this.validarPolitica(),
    };

    return resultado;
  }
}
```

## 14.5 Implementaciones Sectoriales

### 14.5.1 Sector Financiero

```mermaid
graph TB
    subgraph Banco
        A[Cliente] --> B[Solicitud]
        B --> C[Validación]
        C --> D[Firma PKCS12]
    end

    subgraph Superintendencia
        D --> E[Registro]
        E --> F[Auditoría]
    end
```

### 14.5.2 Sector Público

Flujo de documentos oficiales:

```yaml
workflow_documento:
  pasos:
    - recepcion:
        validaciones:
          - autenticidad_remitente
          - vigencia_certificado
    - procesamiento:
        acciones:
          - registro_quipux
          - asignacion_tramite
    - firma:
        tipo: PKCS12
        sellos:
          - tiempo
          - institución
    - archivo:
        metadatos:
          - hash_documento
          - fecha_firma
          - firmante
```

## 14.6 Consideraciones de Seguridad

### 14.6.1 Protección de Claves Privadas

```javascript
class GestorPKCS12 {
  constructor() {
    this.politicas = {
      intentosMaximos: 3,
      bloqueoTemporal: 15, // minutos
      longitudMinimaClave: 12,
      complejidadRequerida: true,
    };
  }

  async protegerClave(pkcs12) {
    // Implementación segura según normativa ecuatoriana
  }
}
```

### 14.6.2 Validación de Certificados

```mermaid
sequenceDiagram
    participant Sistema
    participant OCSP
    participant TSA
    participant Registro

    Sistema->>OCSP: Consulta estado
    OCSP->>Sistema: Respuesta
    Sistema->>TSA: Solicita sello
    TSA->>Sistema: Sello tiempo
    Sistema->>Registro: Registra validación
```

## 14.7 Buenas Prácticas Específicas

1. **Verificación de Identidad**

   - Validación biométrica
   - Documentos de respaldo
   - Registro de verificación

2. **Gestión de Certificados**

   - Renovación anticipada
   - Respaldo seguro
   - Registro de uso

3. **Cumplimiento Normativo**
   - Auditorías periódicas
   - Actualizaciones de política
   - Reportes de cumplimiento

## 14.8 Ejemplos de Implementación

### 14.8.1 Firma de Documento PDF

```javascript
async function firmarPDFEcuador(documento, certificado) {
  const opciones = {
    // Configuración según normativa ecuatoriana
    razon: "Firmado digitalmente por",
    ubicacion: "Quito, Ecuador",
    contacto: certificado.subject.email,
    selloTiempo: true,
    visualizacion: {
      pagina: 1,
      posX: 200,
      posY: 150,
      ancho: 200,
      alto: 50,
    },
  };

  return await signPDF(documento, certificado, opciones);
}
```

### 14.8.2 Validación de Firma

```javascript
class ValidadorFirmaEcuador {
  async validarFirma(documento) {
    try {
      // Validaciones requeridas por normativa ecuatoriana
      await this.validarCertificado();
      await this.validarOCSP();
      await this.validarSelloTiempo();
      await this.validarIntegridad();

      return {
        valido: true,
        detalles: this.generarReporte(),
      };
    } catch (error) {
      this.registrarError(error);
      throw new Error("Error en validación de firma");
    }
  }
}
```

## 14.9 Resolución de Problemas Comunes

### 14.9.1 Problemas de Certificados

```mermaid
graph TB
    A[Problema] --> B{Tipo}
    B -->|Expirado| C[Renovar]
    B -->|Revocado| D[Reemitir]
    B -->|Formato| E[Convertir]
    C --> F[Validar]
    D --> F
    E --> F
```

### 14.9.2 Errores de Firma

Guía de resolución:

1. Verificar estado del certificado
2. Validar formato PKCS12
3. Comprobar políticas de firma
4. Verificar conectividad con TSA
5. Validar permisos de archivo

## 14.10 Recursos Adicionales

1. **Referencias Normativas**

   - Ley de Comercio Electrónico
   - Normativas ARCOTEL
   - Estándares técnicos

2. **Herramientas Recomendadas**

   - Validadores oficiales
   - Visualizadores de firma
   - Utilidades de conversión

3. **Documentación Técnica**
   - Manuales de integración
   - Guías de implementación
   - Ejemplos de código
