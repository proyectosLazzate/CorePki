# Capítulo 19: Créditos y Licencia

## 19.1 Autoría del proyecto

Este proyecto PKI Core ha sido desarrollado por DeployWe-go, con el objetivo de proporcionar una infraestructura de clave pública robusta, flexible y de código abierto.

### Equipo principal

```mermaid
mindmap
  root((PKI Core))
    Desarrollo
      Arquitectura
      Implementación
      Testing
    Documentación
      Técnica
      Usuario
      API
    DevOps
      CI/CD
      Seguridad
      Despliegue
```

### Mantenedores principales

- Henry Gómez ([@henrygd](https://github.com/henrygd))
  - Arquitecto principal
  - Desarrollo core
  - Documentación técnica

## 19.2 Colaboradores y contribuyentes

### Contribuciones destacadas

```mermaid
graph LR
    A[Core] --> B[Módulos]
    A --> C[Docs]
    A --> D[Tests]

    B --> E[Auth]
    B --> F[API]
    B --> G[CLI]

    C --> H[Manual]
    C --> I[API Docs]

    D --> J[Unit]
    D --> K[Integration]
```

### Agradecimientos especiales

Agradecemos especialmente a:

- La comunidad OpenSSL por su excelente trabajo y documentación
- Los desarrolladores de Node.js por la plataforma base
- La comunidad de código abierto por sus valiosas contribuciones
- Todos los usuarios que han proporcionado feedback y reportado issues

## 19.3 Licencia de uso

### Términos de licencia

Este proyecto está licenciado bajo los términos de la licencia MIT.

```
MIT License

Copyright (c) 2025 DeployWe-go

Por la presente se concede permiso, libre de cargos, a cualquier persona que obtenga una copia
de este software y de los archivos de documentación asociados (el "Software"), para utilizar
el Software sin restricción, incluyendo sin limitación los derechos a usar, copiar, modificar,
fusionar, publicar, distribuir, sublicenciar, y/o vender copias del Software, y a permitir a
las personas a las que se les proporcione el Software a hacer lo mismo, sujeto a las siguientes
condiciones:

El aviso de copyright anterior y este aviso de permiso se incluirán en todas las copias o partes
sustanciales del Software.

EL SOFTWARE SE PROPORCIONA "COMO ESTÁ", SIN GARANTÍA DE NINGÚN TIPO, EXPRESA O IMPLÍCITA,
INCLUYENDO PERO NO LIMITADO A GARANTÍAS DE COMERCIALIZACIÓN, IDONEIDAD PARA UN PROPÓSITO
PARTICULAR Y NO INFRACCIÓN. EN NINGÚN CASO LOS AUTORES O TITULARES DEL COPYRIGHT SERÁN
RESPONSABLES DE NINGUNA RECLAMACIÓN, DAÑOS U OTRAS RESPONSABILIDADES, YA SEA EN UNA ACCIÓN
DE CONTRATO, AGRAVIO O CUALQUIER OTRO MOTIVO, QUE SURJA DE O EN CONEXIÓN CON EL SOFTWARE
O EL USO U OTRO TIPO DE ACCIONES EN EL SOFTWARE.
```

### Uso comercial

- Se permite el uso comercial del software
- No se requiere la publicación de código modificado
- Se debe incluir el aviso de copyright y licencia
- No hay garantía proporcionada
- Los autores no son responsables de daños

### Contribuciones

Todas las contribuciones al proyecto están sujetas a la misma licencia MIT.

### Paquetes de terceros

Este proyecto utiliza varios paquetes de código abierto. Sus licencias respectivas se pueden encontrar en:

- `node_modules/*/LICENSE`
- Los archivos individuales de licencia en cada dependencia
- El archivo `package.json` para referencias a licencias

### Avisos adicionales

1. **Marcas registradas**: Los nombres de productos y compañías mencionados pueden ser marcas registradas de sus respectivos dueños.

2. **Componentes de terceros**: Algunos componentes pueden estar cubiertos por licencias diferentes. Consulte la documentación específica de cada componente.

3. **Uso de OpenSSL**: Este producto incluye software desarrollado por el proyecto OpenSSL para su uso en el OpenSSL Toolkit (http://www.openssl.org/)

### Contacto legal

Para consultas sobre la licencia o asuntos legales:

- Email: legal@deploywego.com
- Website: https://www.deploywego.com/legal
- GitHub: https://github.com/DeployWe-go/PKICore/issues
