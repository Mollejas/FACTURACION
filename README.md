# Sistema de Facturación y Ventas - CFDI 4.0

Sistema completo de facturación electrónica para México desarrollado en ASP.NET Web Forms con VB.NET.

## Tecnologías

- **Backend**: ASP.NET Web Forms 4.8 con VB.NET
- **Base de datos**: SQL Server Express
- **Frontend**: Bootstrap 5, Bootstrap Icons
- **Arquitectura**: Capas (Presentación, Negocio, Datos)

## Estructura del Proyecto

```
FACTURACION/
├── Database/
│   ├── 01_CreateDatabase.sql      # Estructura de tablas
│   ├── 02_CatalogosSAT.sql        # Datos de catálogos SAT
│   └── 03_StoredProcedures.sql    # Stored procedures
│
└── SistemaFacturacion/
    ├── App_Code/
    │   ├── DAL/                   # Capa de acceso a datos
    │   │   ├── ConexionDB.vb
    │   │   ├── ClientesDAL.vb
    │   │   ├── ArticulosDAL.vb
    │   │   ├── CatalogosSATDAL.vb
    │   │   └── DocumentosVentasDAL.vb
    │   └── BLL/                   # Capa de negocio
    │       ├── VentasBLL.vb
    │       └── CFDIBLL.vb         # Generador de CFDI 4.0
    ├── Catalogos/                 # Páginas de catálogos
    │   └── Clientes.aspx
    ├── Ventas/                    # Módulo de ventas
    │   ├── NuevoDocumento.aspx
    │   └── Facturas.aspx
    ├── Cobranza/                  # Módulo de cobranza
    │   └── Cobranza.aspx
    ├── Site.Master                # Página maestra
    ├── Default.aspx               # Página de inicio
    └── Web.config                 # Configuración
```

## Módulos Incluidos

### 1. Catálogos
- **Clientes**: Datos generales y fiscales CFDI 4.0
- **Proveedores**: Gestión de proveedores
- **Artículos**: Con claves SAT (ClaveProdServ, ClaveUnidad)
- **Marcas/Submarcas**: Clasificación de productos
- **Empresa (Emisor)**: Datos fiscales y certificados

### 2. Ventas
- **Cotizaciones (COT)**: Propuestas comerciales
- **Pedidos (PED)**: Órdenes de venta
- **Remisiones (REM)**: Notas de entrega
- **Facturas (FAC)**: CFDI timbrado

**Flujo de documentos**: COT → PED → REM/FAC

### 3. Cobranza
- Registro de pagos
- Aplicación a facturas/remisiones
- Pagos parciales
- Estado de cuenta de clientes

### 4. CFDI 4.0
- Generación de XML según Anexo 20 del SAT
- Nodos: Comprobante, Emisor, Receptor, Conceptos, Impuestos
- Preparado para timbrado con PAC
- Soporte para cancelación

## Instalación

### 1. Base de Datos

```sql
-- Ejecutar en orden:
1. Database/01_CreateDatabase.sql
2. Database/02_CatalogosSAT.sql
3. Database/03_StoredProcedures.sql
```

### 2. Configuración

Editar `Web.config`:

```xml
<connectionStrings>
    <add name="VENTAS"
         connectionString="Data Source=TU_SERVIDOR\SQLEXPRESS;Initial Catalog=VENTAS;Integrated Security=True"
         providerName="System.Data.SqlClient" />
</connectionStrings>
```

### 3. Datos Iniciales

Insertar registro de empresa:

```sql
INSERT INTO Empresa (RazonSocial, RFC, RegimenFiscalSAT, CodigoPostal)
VALUES ('Mi Empresa SA de CV', 'MIE123456789', '601', '06600')
```

## Catálogos SAT Incluidos

- `Sat_RegimenFiscal`: Regímenes fiscales
- `Sat_UsoCFDI`: Usos de CFDI
- `Sat_FormaPago`: Formas de pago
- `Sat_MetodoPago`: Métodos de pago
- `Sat_Moneda`: Monedas
- `Sat_ClaveProdServ`: Productos/servicios SAT
- `Sat_ClaveUnidad`: Unidades de medida SAT

## Integración con PAC

El sistema genera el XML CFDI 4.0 listo para timbrar. Para conectar con un PAC:

1. Configurar credenciales PAC en tabla `Empresa`
2. Modificar método `TimbrarCFDI` en `CFDIBLL.vb`
3. Implementar llamada al web service del PAC elegido

## Características Técnicas

- **Stored Procedures**: Todas las operaciones CRUD
- **Transacciones**: En ventas, cobranza y timbrado
- **Validaciones**: Cliente y servidor
- **Manejo de errores**: Try/catch con logging
- **Seguridad**: Sin SQL injection (parámetros)

## Requerimientos

- Windows Server / Windows 10+
- IIS 7.5+
- .NET Framework 4.8
- SQL Server Express 2017+

## Autor

Sistema generado para gestión de facturación electrónica CFDI 4.0 México.
