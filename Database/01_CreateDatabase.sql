-- =====================================================================
-- SISTEMA DE FACTURACIÓN Y VENTAS - CFDI 4.0
-- Script de Creación de Base de Datos
-- SQL Server Express
-- =====================================================================

USE master
GO

-- Eliminar base de datos si existe
IF EXISTS (SELECT name FROM sys.databases WHERE name = N'VENTAS')
BEGIN
    ALTER DATABASE VENTAS SET SINGLE_USER WITH ROLLBACK IMMEDIATE
    DROP DATABASE VENTAS
END
GO

-- Crear base de datos
CREATE DATABASE VENTAS
GO

USE VENTAS
GO

-- =====================================================================
-- TABLAS DE CATÁLOGOS SAT
-- =====================================================================

-- Catálogo de Régimen Fiscal SAT
CREATE TABLE Sat_RegimenFiscal (
    Clave VARCHAR(3) NOT NULL PRIMARY KEY,
    Descripcion VARCHAR(200) NOT NULL,
    Fisica BIT NOT NULL DEFAULT 1,
    Moral BIT NOT NULL DEFAULT 1,
    Activo BIT NOT NULL DEFAULT 1
)
GO

-- Catálogo de Uso de CFDI SAT
CREATE TABLE Sat_UsoCFDI (
    Clave VARCHAR(4) NOT NULL PRIMARY KEY,
    Descripcion VARCHAR(200) NOT NULL,
    Fisica BIT NOT NULL DEFAULT 1,
    Moral BIT NOT NULL DEFAULT 1,
    Activo BIT NOT NULL DEFAULT 1
)
GO

-- Catálogo de Forma de Pago SAT
CREATE TABLE Sat_FormaPago (
    Clave VARCHAR(2) NOT NULL PRIMARY KEY,
    Descripcion VARCHAR(100) NOT NULL,
    Activo BIT NOT NULL DEFAULT 1
)
GO

-- Catálogo de Método de Pago SAT
CREATE TABLE Sat_MetodoPago (
    Clave VARCHAR(3) NOT NULL PRIMARY KEY,
    Descripcion VARCHAR(50) NOT NULL,
    Activo BIT NOT NULL DEFAULT 1
)
GO

-- Catálogo de Moneda SAT
CREATE TABLE Sat_Moneda (
    Clave VARCHAR(3) NOT NULL PRIMARY KEY,
    Descripcion VARCHAR(100) NOT NULL,
    Decimales INT NOT NULL DEFAULT 2,
    Activo BIT NOT NULL DEFAULT 1
)
GO

-- Catálogo de Clave de Producto/Servicio SAT
CREATE TABLE Sat_ClaveProdServ (
    Clave VARCHAR(8) NOT NULL PRIMARY KEY,
    Descripcion VARCHAR(500) NOT NULL,
    IncluirIVATrasladado BIT NULL,
    IncluirIEPSTrasladado BIT NULL,
    Activo BIT NOT NULL DEFAULT 1
)
GO

-- Catálogo de Clave de Unidad SAT
CREATE TABLE Sat_ClaveUnidad (
    Clave VARCHAR(3) NOT NULL PRIMARY KEY,
    Nombre VARCHAR(100) NOT NULL,
    Descripcion VARCHAR(500) NULL,
    Activo BIT NOT NULL DEFAULT 1
)
GO

-- Índices para catálogos SAT
CREATE INDEX IX_Sat_ClaveProdServ_Descripcion ON Sat_ClaveProdServ(Descripcion)
CREATE INDEX IX_Sat_ClaveUnidad_Nombre ON Sat_ClaveUnidad(Nombre)
GO

-- =====================================================================
-- TABLA EMPRESA (EMISOR)
-- =====================================================================

CREATE TABLE Empresa (
    EmpresaId INT IDENTITY(1,1) PRIMARY KEY,
    RazonSocial VARCHAR(300) NOT NULL,
    RFC VARCHAR(13) NOT NULL UNIQUE,
    RegimenFiscalSAT VARCHAR(3) NOT NULL,
    CodigoPostal VARCHAR(5) NOT NULL,
    Calle VARCHAR(200) NULL,
    NumeroExterior VARCHAR(50) NULL,
    NumeroInterior VARCHAR(50) NULL,
    Colonia VARCHAR(200) NULL,
    Localidad VARCHAR(200) NULL,
    Municipio VARCHAR(200) NULL,
    Estado VARCHAR(100) NULL,
    Pais VARCHAR(100) DEFAULT 'México',
    Telefono VARCHAR(50) NULL,
    Email VARCHAR(100) NULL,
    -- Certificados
    RutaCER VARCHAR(500) NULL,
    RutaKEY VARCHAR(500) NULL,
    PasswordKey VARCHAR(100) NULL,
    NoCertificado VARCHAR(20) NULL,
    CertificadoBase64 TEXT NULL,
    -- Configuración PAC
    PACNombre VARCHAR(100) NULL,
    PACUsuario VARCHAR(100) NULL,
    PACPassword VARCHAR(100) NULL,
    PACURL VARCHAR(500) NULL,
    PACModoProduccion BIT DEFAULT 0,
    -- Control
    LogoPath VARCHAR(500) NULL,
    Activo BIT NOT NULL DEFAULT 1,
    FechaCreacion DATETIME DEFAULT GETDATE(),
    FechaModificacion DATETIME NULL,
    CONSTRAINT FK_Empresa_RegimenFiscal FOREIGN KEY (RegimenFiscalSAT)
        REFERENCES Sat_RegimenFiscal(Clave)
)
GO

-- =====================================================================
-- TABLAS DE CLIENTES
-- =====================================================================

CREATE TABLE Clientes (
    ClienteId INT IDENTITY(1,1) PRIMARY KEY,
    Codigo VARCHAR(20) NOT NULL UNIQUE,
    NombreComercial VARCHAR(300) NOT NULL,
    RazonSocial VARCHAR(300) NOT NULL,
    RFC VARCHAR(13) NOT NULL,
    -- Dirección
    Calle VARCHAR(200) NULL,
    NumeroExterior VARCHAR(50) NULL,
    NumeroInterior VARCHAR(50) NULL,
    Colonia VARCHAR(200) NULL,
    CodigoPostal VARCHAR(5) NOT NULL,
    Localidad VARCHAR(200) NULL,
    Municipio VARCHAR(200) NULL,
    Estado VARCHAR(100) NULL,
    Pais VARCHAR(100) DEFAULT 'México',
    -- Contacto
    Telefono VARCHAR(50) NULL,
    Email VARCHAR(100) NULL,
    Contacto VARCHAR(200) NULL,
    -- Datos fiscales CFDI 4.0
    RegimenFiscalSAT VARCHAR(3) NOT NULL,
    UsoCFDI_Clave VARCHAR(4) NOT NULL,
    -- Crédito
    LimiteCredito DECIMAL(18,2) DEFAULT 0,
    DiasCredito INT DEFAULT 0,
    -- Control
    Estatus VARCHAR(1) DEFAULT 'A', -- A=Activo, I=Inactivo
    FechaCreacion DATETIME DEFAULT GETDATE(),
    FechaModificacion DATETIME NULL,
    CONSTRAINT FK_Cliente_RegimenFiscal FOREIGN KEY (RegimenFiscalSAT)
        REFERENCES Sat_RegimenFiscal(Clave),
    CONSTRAINT FK_Cliente_UsoCFDI FOREIGN KEY (UsoCFDI_Clave)
        REFERENCES Sat_UsoCFDI(Clave)
)
GO

CREATE INDEX IX_Clientes_RFC ON Clientes(RFC)
CREATE INDEX IX_Clientes_RazonSocial ON Clientes(RazonSocial)
CREATE INDEX IX_Clientes_Codigo ON Clientes(Codigo)
GO

-- =====================================================================
-- TABLAS DE PROVEEDORES
-- =====================================================================

CREATE TABLE Proveedores (
    ProveedorId INT IDENTITY(1,1) PRIMARY KEY,
    Codigo VARCHAR(20) NOT NULL UNIQUE,
    NombreComercial VARCHAR(300) NOT NULL,
    RazonSocial VARCHAR(300) NOT NULL,
    RFC VARCHAR(13) NOT NULL,
    -- Dirección
    Calle VARCHAR(200) NULL,
    NumeroExterior VARCHAR(50) NULL,
    NumeroInterior VARCHAR(50) NULL,
    Colonia VARCHAR(200) NULL,
    CodigoPostal VARCHAR(5) NULL,
    Localidad VARCHAR(200) NULL,
    Municipio VARCHAR(200) NULL,
    Estado VARCHAR(100) NULL,
    Pais VARCHAR(100) DEFAULT 'México',
    -- Contacto
    Telefono VARCHAR(50) NULL,
    Email VARCHAR(100) NULL,
    Contacto VARCHAR(200) NULL,
    -- Datos fiscales
    RegimenFiscalSAT VARCHAR(3) NULL,
    -- Crédito
    DiasCredito INT DEFAULT 0,
    -- Control
    Estatus VARCHAR(1) DEFAULT 'A',
    FechaCreacion DATETIME DEFAULT GETDATE(),
    FechaModificacion DATETIME NULL,
    CONSTRAINT FK_Proveedor_RegimenFiscal FOREIGN KEY (RegimenFiscalSAT)
        REFERENCES Sat_RegimenFiscal(Clave)
)
GO

CREATE INDEX IX_Proveedores_RFC ON Proveedores(RFC)
CREATE INDEX IX_Proveedores_RazonSocial ON Proveedores(RazonSocial)
GO

-- =====================================================================
-- TABLAS DE MARCAS Y SUBMARCAS
-- =====================================================================

CREATE TABLE Marcas (
    MarcaId INT IDENTITY(1,1) PRIMARY KEY,
    Nombre VARCHAR(100) NOT NULL UNIQUE,
    Descripcion VARCHAR(300) NULL,
    Estatus VARCHAR(1) DEFAULT 'A',
    FechaCreacion DATETIME DEFAULT GETDATE()
)
GO

CREATE TABLE SubMarcas (
    SubMarcaId INT IDENTITY(1,1) PRIMARY KEY,
    MarcaId INT NOT NULL,
    Nombre VARCHAR(100) NOT NULL,
    Descripcion VARCHAR(300) NULL,
    Estatus VARCHAR(1) DEFAULT 'A',
    FechaCreacion DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_SubMarca_Marca FOREIGN KEY (MarcaId)
        REFERENCES Marcas(MarcaId),
    CONSTRAINT UQ_SubMarca_Marca_Nombre UNIQUE (MarcaId, Nombre)
)
GO

-- =====================================================================
-- TABLA DE ARTÍCULOS
-- =====================================================================

CREATE TABLE Articulos (
    ArticuloId INT IDENTITY(1,1) PRIMARY KEY,
    Codigo VARCHAR(50) NOT NULL UNIQUE,
    Descripcion VARCHAR(500) NOT NULL,
    -- Clasificación
    MarcaId INT NULL,
    SubMarcaId INT NULL,
    -- Unidad interna
    UnidadMedida VARCHAR(10) NOT NULL, -- PZA, CJ, KG, etc.
    -- Precios
    PrecioVenta DECIMAL(18,4) NOT NULL DEFAULT 0,
    CostoPromedio DECIMAL(18,4) NOT NULL DEFAULT 0,
    UltimoCosto DECIMAL(18,4) NOT NULL DEFAULT 0,
    -- Inventario
    Existencia DECIMAL(18,4) NOT NULL DEFAULT 0,
    StockMinimo DECIMAL(18,4) DEFAULT 0,
    StockMaximo DECIMAL(18,4) DEFAULT 0,
    -- Impuestos
    TasaIVA DECIMAL(5,2) DEFAULT 16.00,
    TasaIEPS DECIMAL(5,2) DEFAULT 0,
    -- Catálogos SAT
    ClaveProdServSAT VARCHAR(8) NOT NULL,
    ClaveUnidadSAT VARCHAR(3) NOT NULL,
    -- Control
    Estatus VARCHAR(1) DEFAULT 'A',
    FechaCreacion DATETIME DEFAULT GETDATE(),
    FechaModificacion DATETIME NULL,
    CONSTRAINT FK_Articulo_Marca FOREIGN KEY (MarcaId)
        REFERENCES Marcas(MarcaId),
    CONSTRAINT FK_Articulo_SubMarca FOREIGN KEY (SubMarcaId)
        REFERENCES SubMarcas(SubMarcaId),
    CONSTRAINT FK_Articulo_ClaveProdServ FOREIGN KEY (ClaveProdServSAT)
        REFERENCES Sat_ClaveProdServ(Clave),
    CONSTRAINT FK_Articulo_ClaveUnidad FOREIGN KEY (ClaveUnidadSAT)
        REFERENCES Sat_ClaveUnidad(Clave)
)
GO

CREATE INDEX IX_Articulos_Codigo ON Articulos(Codigo)
CREATE INDEX IX_Articulos_Descripcion ON Articulos(Descripcion)
CREATE INDEX IX_Articulos_ClaveProdServ ON Articulos(ClaveProdServSAT)
GO

-- =====================================================================
-- CONTROL DE SERIES Y FOLIOS
-- =====================================================================

CREATE TABLE SeriesFolios (
    SeriesFoliosId INT IDENTITY(1,1) PRIMARY KEY,
    TipoDocumento VARCHAR(20) NOT NULL, -- VENTA_COT, VENTA_PED, VENTA_REM, VENTA_FAC, etc.
    Serie VARCHAR(10) NOT NULL,
    FolioActual INT NOT NULL DEFAULT 0,
    Prefijo VARCHAR(10) NULL,
    EmpresaId INT NOT NULL,
    Activo BIT DEFAULT 1,
    CONSTRAINT FK_SeriesFolios_Empresa FOREIGN KEY (EmpresaId)
        REFERENCES Empresa(EmpresaId),
    CONSTRAINT UQ_SeriesFolios_Tipo_Serie UNIQUE (TipoDocumento, Serie, EmpresaId)
)
GO

-- =====================================================================
-- DOCUMENTOS DE VENTAS
-- =====================================================================

CREATE TABLE DocumentosVentas (
    DocumentoVentaId INT IDENTITY(1,1) PRIMARY KEY,
    TipoDocumento VARCHAR(3) NOT NULL, -- COT, PED, REM, FAC
    Serie VARCHAR(10) NOT NULL,
    Folio INT NOT NULL,
    -- Referencias
    EmpresaId INT NOT NULL,
    ClienteId INT NOT NULL,
    -- Documento origen (para trazabilidad)
    OrigenDocumentoId INT NULL,
    OrigenTipoDocumento VARCHAR(3) NULL,
    -- Fechas
    Fecha DATETIME NOT NULL DEFAULT GETDATE(),
    FechaVencimiento DATETIME NULL,
    -- Moneda
    MonedaClave VARCHAR(3) NOT NULL DEFAULT 'MXN',
    TipoCambio DECIMAL(18,6) NOT NULL DEFAULT 1,
    -- Pago
    FormaPagoClave VARCHAR(2) NULL,
    MetodoPagoClave VARCHAR(3) NULL,
    CondicionesPago VARCHAR(200) NULL,
    -- Importes
    Subtotal DECIMAL(18,2) NOT NULL DEFAULT 0,
    Descuento DECIMAL(18,2) NOT NULL DEFAULT 0,
    IVA DECIMAL(18,2) NOT NULL DEFAULT 0,
    IEPS DECIMAL(18,2) NOT NULL DEFAULT 0,
    Total DECIMAL(18,2) NOT NULL DEFAULT 0,
    Saldo DECIMAL(18,2) NOT NULL DEFAULT 0,
    -- Observaciones
    Observaciones VARCHAR(500) NULL,
    -- Control
    Estatus VARCHAR(1) NOT NULL DEFAULT 'B', -- B=Borrador, E=Emitido, C=Cancelado, P=Pagado, A=Parcial
    FechaCreacion DATETIME DEFAULT GETDATE(),
    FechaModificacion DATETIME NULL,
    UsuarioCreacion VARCHAR(50) NULL,
    UsuarioModificacion VARCHAR(50) NULL,
    CONSTRAINT FK_DocVentas_Empresa FOREIGN KEY (EmpresaId)
        REFERENCES Empresa(EmpresaId),
    CONSTRAINT FK_DocVentas_Cliente FOREIGN KEY (ClienteId)
        REFERENCES Clientes(ClienteId),
    CONSTRAINT FK_DocVentas_Moneda FOREIGN KEY (MonedaClave)
        REFERENCES Sat_Moneda(Clave),
    CONSTRAINT FK_DocVentas_FormaPago FOREIGN KEY (FormaPagoClave)
        REFERENCES Sat_FormaPago(Clave),
    CONSTRAINT FK_DocVentas_MetodoPago FOREIGN KEY (MetodoPagoClave)
        REFERENCES Sat_MetodoPago(Clave),
    CONSTRAINT FK_DocVentas_Origen FOREIGN KEY (OrigenDocumentoId)
        REFERENCES DocumentosVentas(DocumentoVentaId),
    CONSTRAINT UQ_DocVentas_Tipo_Serie_Folio UNIQUE (TipoDocumento, Serie, Folio, EmpresaId)
)
GO

CREATE INDEX IX_DocVentas_Cliente ON DocumentosVentas(ClienteId)
CREATE INDEX IX_DocVentas_Fecha ON DocumentosVentas(Fecha)
CREATE INDEX IX_DocVentas_Tipo ON DocumentosVentas(TipoDocumento)
CREATE INDEX IX_DocVentas_Estatus ON DocumentosVentas(Estatus)
GO

-- Detalle de Ventas
CREATE TABLE DocumentosVentasDetalle (
    DocumentoVentaDetalleId INT IDENTITY(1,1) PRIMARY KEY,
    DocumentoVentaId INT NOT NULL,
    ArticuloId INT NOT NULL,
    -- Cantidades
    Cantidad DECIMAL(18,4) NOT NULL,
    PrecioUnitario DECIMAL(18,4) NOT NULL,
    Descuento DECIMAL(18,2) NOT NULL DEFAULT 0,
    DescuentoPorcentaje DECIMAL(5,2) NOT NULL DEFAULT 0,
    -- Impuestos
    TasaIVA DECIMAL(5,2) NOT NULL DEFAULT 16,
    IVA DECIMAL(18,2) NOT NULL DEFAULT 0,
    TasaIEPS DECIMAL(5,2) NOT NULL DEFAULT 0,
    IEPS DECIMAL(18,2) NOT NULL DEFAULT 0,
    -- Totales
    Subtotal DECIMAL(18,2) NOT NULL DEFAULT 0,
    TotalLinea DECIMAL(18,2) NOT NULL DEFAULT 0,
    -- SAT
    ClaveProdServSAT VARCHAR(8) NOT NULL,
    ClaveUnidadSAT VARCHAR(3) NOT NULL,
    Descripcion VARCHAR(500) NOT NULL,
    -- Control
    NumeroLinea INT NOT NULL,
    CONSTRAINT FK_DocVentasDet_DocVentas FOREIGN KEY (DocumentoVentaId)
        REFERENCES DocumentosVentas(DocumentoVentaId) ON DELETE CASCADE,
    CONSTRAINT FK_DocVentasDet_Articulo FOREIGN KEY (ArticuloId)
        REFERENCES Articulos(ArticuloId)
)
GO

CREATE INDEX IX_DocVentasDet_Documento ON DocumentosVentasDetalle(DocumentoVentaId)
CREATE INDEX IX_DocVentasDet_Articulo ON DocumentosVentasDetalle(ArticuloId)
GO

-- =====================================================================
-- DOCUMENTOS DE COMPRAS
-- =====================================================================

CREATE TABLE DocumentosCompras (
    DocumentoCompraId INT IDENTITY(1,1) PRIMARY KEY,
    TipoDocumento VARCHAR(3) NOT NULL, -- COT, PED, ENT, FAC
    Serie VARCHAR(10) NOT NULL,
    Folio INT NOT NULL,
    -- Referencias
    EmpresaId INT NOT NULL,
    ProveedorId INT NOT NULL,
    -- Documento origen
    OrigenDocumentoId INT NULL,
    OrigenTipoDocumento VARCHAR(3) NULL,
    -- Fechas
    Fecha DATETIME NOT NULL DEFAULT GETDATE(),
    FechaVencimiento DATETIME NULL,
    -- Factura proveedor
    FacturaProveedor VARCHAR(50) NULL,
    -- Moneda
    MonedaClave VARCHAR(3) NOT NULL DEFAULT 'MXN',
    TipoCambio DECIMAL(18,6) NOT NULL DEFAULT 1,
    -- Importes
    Subtotal DECIMAL(18,2) NOT NULL DEFAULT 0,
    Descuento DECIMAL(18,2) NOT NULL DEFAULT 0,
    IVA DECIMAL(18,2) NOT NULL DEFAULT 0,
    IEPS DECIMAL(18,2) NOT NULL DEFAULT 0,
    Total DECIMAL(18,2) NOT NULL DEFAULT 0,
    Saldo DECIMAL(18,2) NOT NULL DEFAULT 0,
    -- Observaciones
    Observaciones VARCHAR(500) NULL,
    -- Control
    Estatus VARCHAR(1) NOT NULL DEFAULT 'B',
    FechaCreacion DATETIME DEFAULT GETDATE(),
    FechaModificacion DATETIME NULL,
    UsuarioCreacion VARCHAR(50) NULL,
    CONSTRAINT FK_DocCompras_Empresa FOREIGN KEY (EmpresaId)
        REFERENCES Empresa(EmpresaId),
    CONSTRAINT FK_DocCompras_Proveedor FOREIGN KEY (ProveedorId)
        REFERENCES Proveedores(ProveedorId),
    CONSTRAINT FK_DocCompras_Moneda FOREIGN KEY (MonedaClave)
        REFERENCES Sat_Moneda(Clave),
    CONSTRAINT UQ_DocCompras_Tipo_Serie_Folio UNIQUE (TipoDocumento, Serie, Folio, EmpresaId)
)
GO

CREATE INDEX IX_DocCompras_Proveedor ON DocumentosCompras(ProveedorId)
CREATE INDEX IX_DocCompras_Fecha ON DocumentosCompras(Fecha)
GO

-- Detalle de Compras
CREATE TABLE DocumentosComprasDetalle (
    DocumentoCompraDetalleId INT IDENTITY(1,1) PRIMARY KEY,
    DocumentoCompraId INT NOT NULL,
    ArticuloId INT NOT NULL,
    Cantidad DECIMAL(18,4) NOT NULL,
    Costo DECIMAL(18,4) NOT NULL,
    Descuento DECIMAL(18,2) NOT NULL DEFAULT 0,
    TasaIVA DECIMAL(5,2) NOT NULL DEFAULT 16,
    IVA DECIMAL(18,2) NOT NULL DEFAULT 0,
    TasaIEPS DECIMAL(5,2) NOT NULL DEFAULT 0,
    IEPS DECIMAL(18,2) NOT NULL DEFAULT 0,
    Subtotal DECIMAL(18,2) NOT NULL DEFAULT 0,
    TotalLinea DECIMAL(18,2) NOT NULL DEFAULT 0,
    NumeroLinea INT NOT NULL,
    CONSTRAINT FK_DocComprasDet_DocCompras FOREIGN KEY (DocumentoCompraId)
        REFERENCES DocumentosCompras(DocumentoCompraId) ON DELETE CASCADE,
    CONSTRAINT FK_DocComprasDet_Articulo FOREIGN KEY (ArticuloId)
        REFERENCES Articulos(ArticuloId)
)
GO

-- =====================================================================
-- CFDI FACTURAS
-- =====================================================================

CREATE TABLE CFDI_Facturas (
    CFDIId INT IDENTITY(1,1) PRIMARY KEY,
    DocumentoVentaId INT NOT NULL UNIQUE,
    -- Datos del CFDI
    Version VARCHAR(5) NOT NULL DEFAULT '4.0',
    Serie VARCHAR(10) NOT NULL,
    Folio VARCHAR(20) NOT NULL,
    Fecha DATETIME NOT NULL,
    FormaPago VARCHAR(2) NOT NULL,
    MetodoPago VARCHAR(3) NOT NULL,
    TipoComprobante VARCHAR(1) NOT NULL DEFAULT 'I', -- I=Ingreso, E=Egreso, P=Pago
    LugarExpedicion VARCHAR(5) NOT NULL,
    Moneda VARCHAR(3) NOT NULL DEFAULT 'MXN',
    TipoCambio DECIMAL(18,6) DEFAULT 1,
    CondicionesPago VARCHAR(200) NULL,
    Exportacion VARCHAR(2) NOT NULL DEFAULT '01',
    -- Importes
    Subtotal DECIMAL(18,2) NOT NULL,
    Descuento DECIMAL(18,2) DEFAULT 0,
    Total DECIMAL(18,2) NOT NULL,
    -- Emisor
    EmisorRFC VARCHAR(13) NOT NULL,
    EmisorNombre VARCHAR(300) NOT NULL,
    EmisorRegimenFiscal VARCHAR(3) NOT NULL,
    -- Receptor
    ReceptorRFC VARCHAR(13) NOT NULL,
    ReceptorNombre VARCHAR(300) NOT NULL,
    ReceptorRegimenFiscal VARCHAR(3) NOT NULL,
    ReceptorDomicilioFiscal VARCHAR(5) NOT NULL,
    ReceptorUsoCFDI VARCHAR(4) NOT NULL,
    -- Timbrado
    UUID VARCHAR(36) NULL,
    FechaTimbrado DATETIME NULL,
    SelloCFD TEXT NULL,
    SelloSAT TEXT NULL,
    NoCertificadoSAT VARCHAR(20) NULL,
    NoCertificadoCFD VARCHAR(20) NULL,
    CadenaOriginal TEXT NULL,
    -- XML
    XMLGenerado TEXT NULL,
    XMLTimbrado TEXT NULL,
    -- Control
    EstatusCFDI VARCHAR(1) NOT NULL DEFAULT 'P', -- P=Pendiente, T=Timbrado, C=Cancelado
    EstatusCancelacion VARCHAR(50) NULL,
    MotivoCancelacion VARCHAR(2) NULL,
    FechaCancelacion DATETIME NULL,
    AcuseCancelacion TEXT NULL,
    -- PAC
    PACRespuesta TEXT NULL,
    PACError TEXT NULL,
    -- Auditoría
    FechaCreacion DATETIME DEFAULT GETDATE(),
    FechaModificacion DATETIME NULL,
    CONSTRAINT FK_CFDI_DocVentas FOREIGN KEY (DocumentoVentaId)
        REFERENCES DocumentosVentas(DocumentoVentaId),
    CONSTRAINT FK_CFDI_FormaPago FOREIGN KEY (FormaPago)
        REFERENCES Sat_FormaPago(Clave),
    CONSTRAINT FK_CFDI_MetodoPago FOREIGN KEY (MetodoPago)
        REFERENCES Sat_MetodoPago(Clave),
    CONSTRAINT FK_CFDI_Moneda FOREIGN KEY (Moneda)
        REFERENCES Sat_Moneda(Clave)
)
GO

CREATE INDEX IX_CFDI_UUID ON CFDI_Facturas(UUID)
CREATE INDEX IX_CFDI_Fecha ON CFDI_Facturas(Fecha)
CREATE INDEX IX_CFDI_Estatus ON CFDI_Facturas(EstatusCFDI)
GO

-- =====================================================================
-- COBRANZA
-- =====================================================================

CREATE TABLE Cobranzas (
    CobranzaId INT IDENTITY(1,1) PRIMARY KEY,
    EmpresaId INT NOT NULL,
    ClienteId INT NOT NULL,
    -- Datos del pago
    Fecha DATETIME NOT NULL DEFAULT GETDATE(),
    Importe DECIMAL(18,2) NOT NULL,
    FormaPagoClave VARCHAR(2) NOT NULL,
    MetodoPagoClave VARCHAR(3) NULL,
    Referencia VARCHAR(100) NULL,
    NumeroCuenta VARCHAR(20) NULL,
    Observaciones VARCHAR(500) NULL,
    -- Control
    Estatus VARCHAR(1) DEFAULT 'A', -- A=Activo, C=Cancelado
    FechaCreacion DATETIME DEFAULT GETDATE(),
    UsuarioCreacion VARCHAR(50) NULL,
    CONSTRAINT FK_Cobranza_Empresa FOREIGN KEY (EmpresaId)
        REFERENCES Empresa(EmpresaId),
    CONSTRAINT FK_Cobranza_Cliente FOREIGN KEY (ClienteId)
        REFERENCES Clientes(ClienteId),
    CONSTRAINT FK_Cobranza_FormaPago FOREIGN KEY (FormaPagoClave)
        REFERENCES Sat_FormaPago(Clave),
    CONSTRAINT FK_Cobranza_MetodoPago FOREIGN KEY (MetodoPagoClave)
        REFERENCES Sat_MetodoPago(Clave)
)
GO

CREATE INDEX IX_Cobranza_Cliente ON Cobranzas(ClienteId)
CREATE INDEX IX_Cobranza_Fecha ON Cobranzas(Fecha)
GO

-- Detalle de Cobranza (aplicación de pagos)
CREATE TABLE CobranzasDetalle (
    CobranzaDetalleId INT IDENTITY(1,1) PRIMARY KEY,
    CobranzaId INT NOT NULL,
    DocumentoVentaId INT NOT NULL,
    ImporteAplicado DECIMAL(18,2) NOT NULL,
    SaldoAntes DECIMAL(18,2) NOT NULL,
    SaldoDespues DECIMAL(18,2) NOT NULL,
    CONSTRAINT FK_CobDet_Cobranza FOREIGN KEY (CobranzaId)
        REFERENCES Cobranzas(CobranzaId) ON DELETE CASCADE,
    CONSTRAINT FK_CobDet_DocVentas FOREIGN KEY (DocumentoVentaId)
        REFERENCES DocumentosVentas(DocumentoVentaId)
)
GO

-- =====================================================================
-- TABLA DE LOG DE ERRORES
-- =====================================================================

CREATE TABLE LogErrores (
    LogId INT IDENTITY(1,1) PRIMARY KEY,
    Fecha DATETIME DEFAULT GETDATE(),
    Usuario VARCHAR(50) NULL,
    Modulo VARCHAR(100) NULL,
    Procedimiento VARCHAR(200) NULL,
    NumeroError INT NULL,
    MensajeError VARCHAR(MAX) NULL,
    LineaError INT NULL,
    DatosAdicionales VARCHAR(MAX) NULL
)
GO

PRINT 'Tablas creadas exitosamente'
GO
