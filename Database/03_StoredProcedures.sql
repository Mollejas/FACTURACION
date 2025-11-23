-- =====================================================================
-- STORED PROCEDURES - SISTEMA DE FACTURACIÓN
-- =====================================================================

USE VENTAS
GO

-- =====================================================================
-- SP PARA REGISTRO DE ERRORES
-- =====================================================================
CREATE OR ALTER PROCEDURE sp_RegistrarError
    @Usuario VARCHAR(50) = NULL,
    @Modulo VARCHAR(100) = NULL,
    @Procedimiento VARCHAR(200) = NULL,
    @NumeroError INT = NULL,
    @MensajeError VARCHAR(MAX) = NULL,
    @LineaError INT = NULL,
    @DatosAdicionales VARCHAR(MAX) = NULL
AS
BEGIN
    INSERT INTO LogErrores (Usuario, Modulo, Procedimiento, NumeroError, MensajeError, LineaError, DatosAdicionales)
    VALUES (@Usuario, @Modulo, @Procedimiento, @NumeroError, @MensajeError, @LineaError, @DatosAdicionales)
END
GO

-- =====================================================================
-- SP EMPRESA
-- =====================================================================
CREATE OR ALTER PROCEDURE sp_Empresa_Obtener
    @EmpresaId INT = NULL
AS
BEGIN
    SELECT e.*, rf.Descripcion AS RegimenFiscalDesc
    FROM Empresa e
    INNER JOIN Sat_RegimenFiscal rf ON e.RegimenFiscalSAT = rf.Clave
    WHERE (@EmpresaId IS NULL OR e.EmpresaId = @EmpresaId)
    AND e.Activo = 1
END
GO

CREATE OR ALTER PROCEDURE sp_Empresa_Guardar
    @EmpresaId INT = NULL OUTPUT,
    @RazonSocial VARCHAR(300),
    @RFC VARCHAR(13),
    @RegimenFiscalSAT VARCHAR(3),
    @CodigoPostal VARCHAR(5),
    @Calle VARCHAR(200) = NULL,
    @NumeroExterior VARCHAR(50) = NULL,
    @NumeroInterior VARCHAR(50) = NULL,
    @Colonia VARCHAR(200) = NULL,
    @Localidad VARCHAR(200) = NULL,
    @Municipio VARCHAR(200) = NULL,
    @Estado VARCHAR(100) = NULL,
    @Telefono VARCHAR(50) = NULL,
    @Email VARCHAR(100) = NULL,
    @RutaCER VARCHAR(500) = NULL,
    @RutaKEY VARCHAR(500) = NULL,
    @PasswordKey VARCHAR(100) = NULL,
    @NoCertificado VARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON
    BEGIN TRY
        IF @EmpresaId IS NULL OR @EmpresaId = 0
        BEGIN
            INSERT INTO Empresa (RazonSocial, RFC, RegimenFiscalSAT, CodigoPostal, Calle, NumeroExterior,
                NumeroInterior, Colonia, Localidad, Municipio, Estado, Telefono, Email,
                RutaCER, RutaKEY, PasswordKey, NoCertificado)
            VALUES (@RazonSocial, @RFC, @RegimenFiscalSAT, @CodigoPostal, @Calle, @NumeroExterior,
                @NumeroInterior, @Colonia, @Localidad, @Municipio, @Estado, @Telefono, @Email,
                @RutaCER, @RutaKEY, @PasswordKey, @NoCertificado)

            SET @EmpresaId = SCOPE_IDENTITY()
        END
        ELSE
        BEGIN
            UPDATE Empresa SET
                RazonSocial = @RazonSocial,
                RFC = @RFC,
                RegimenFiscalSAT = @RegimenFiscalSAT,
                CodigoPostal = @CodigoPostal,
                Calle = @Calle,
                NumeroExterior = @NumeroExterior,
                NumeroInterior = @NumeroInterior,
                Colonia = @Colonia,
                Localidad = @Localidad,
                Municipio = @Municipio,
                Estado = @Estado,
                Telefono = @Telefono,
                Email = @Email,
                RutaCER = @RutaCER,
                RutaKEY = @RutaKEY,
                PasswordKey = @PasswordKey,
                NoCertificado = @NoCertificado,
                FechaModificacion = GETDATE()
            WHERE EmpresaId = @EmpresaId
        END

        SELECT @EmpresaId AS EmpresaId
    END TRY
    BEGIN CATCH
        EXEC sp_RegistrarError NULL, 'Empresa', 'sp_Empresa_Guardar',
            @@ERROR, ERROR_MESSAGE(), ERROR_LINE(), NULL
        THROW
    END CATCH
END
GO

-- =====================================================================
-- SP CLIENTES
-- =====================================================================
CREATE OR ALTER PROCEDURE sp_Clientes_Listar
    @Estatus VARCHAR(1) = NULL,
    @Busqueda VARCHAR(100) = NULL
AS
BEGIN
    SELECT c.*,
           rf.Descripcion AS RegimenFiscalDesc,
           uc.Descripcion AS UsoCFDIDesc
    FROM Clientes c
    INNER JOIN Sat_RegimenFiscal rf ON c.RegimenFiscalSAT = rf.Clave
    INNER JOIN Sat_UsoCFDI uc ON c.UsoCFDI_Clave = uc.Clave
    WHERE (@Estatus IS NULL OR c.Estatus = @Estatus)
    AND (@Busqueda IS NULL OR c.NombreComercial LIKE '%' + @Busqueda + '%'
         OR c.RazonSocial LIKE '%' + @Busqueda + '%' OR c.RFC LIKE '%' + @Busqueda + '%')
    ORDER BY c.NombreComercial
END
GO

CREATE OR ALTER PROCEDURE sp_Clientes_Obtener
    @ClienteId INT
AS
BEGIN
    SELECT c.*,
           rf.Descripcion AS RegimenFiscalDesc,
           uc.Descripcion AS UsoCFDIDesc
    FROM Clientes c
    INNER JOIN Sat_RegimenFiscal rf ON c.RegimenFiscalSAT = rf.Clave
    INNER JOIN Sat_UsoCFDI uc ON c.UsoCFDI_Clave = uc.Clave
    WHERE c.ClienteId = @ClienteId
END
GO

CREATE OR ALTER PROCEDURE sp_Clientes_Guardar
    @ClienteId INT = NULL OUTPUT,
    @Codigo VARCHAR(20),
    @NombreComercial VARCHAR(300),
    @RazonSocial VARCHAR(300),
    @RFC VARCHAR(13),
    @Calle VARCHAR(200) = NULL,
    @NumeroExterior VARCHAR(50) = NULL,
    @NumeroInterior VARCHAR(50) = NULL,
    @Colonia VARCHAR(200) = NULL,
    @CodigoPostal VARCHAR(5),
    @Localidad VARCHAR(200) = NULL,
    @Municipio VARCHAR(200) = NULL,
    @Estado VARCHAR(100) = NULL,
    @Telefono VARCHAR(50) = NULL,
    @Email VARCHAR(100) = NULL,
    @Contacto VARCHAR(200) = NULL,
    @RegimenFiscalSAT VARCHAR(3),
    @UsoCFDI_Clave VARCHAR(4),
    @LimiteCredito DECIMAL(18,2) = 0,
    @DiasCredito INT = 0,
    @Estatus VARCHAR(1) = 'A'
AS
BEGIN
    SET NOCOUNT ON
    BEGIN TRY
        IF @ClienteId IS NULL OR @ClienteId = 0
        BEGIN
            INSERT INTO Clientes (Codigo, NombreComercial, RazonSocial, RFC, Calle, NumeroExterior,
                NumeroInterior, Colonia, CodigoPostal, Localidad, Municipio, Estado, Telefono, Email,
                Contacto, RegimenFiscalSAT, UsoCFDI_Clave, LimiteCredito, DiasCredito, Estatus)
            VALUES (@Codigo, @NombreComercial, @RazonSocial, @RFC, @Calle, @NumeroExterior,
                @NumeroInterior, @Colonia, @CodigoPostal, @Localidad, @Municipio, @Estado, @Telefono, @Email,
                @Contacto, @RegimenFiscalSAT, @UsoCFDI_Clave, @LimiteCredito, @DiasCredito, @Estatus)

            SET @ClienteId = SCOPE_IDENTITY()
        END
        ELSE
        BEGIN
            UPDATE Clientes SET
                Codigo = @Codigo,
                NombreComercial = @NombreComercial,
                RazonSocial = @RazonSocial,
                RFC = @RFC,
                Calle = @Calle,
                NumeroExterior = @NumeroExterior,
                NumeroInterior = @NumeroInterior,
                Colonia = @Colonia,
                CodigoPostal = @CodigoPostal,
                Localidad = @Localidad,
                Municipio = @Municipio,
                Estado = @Estado,
                Telefono = @Telefono,
                Email = @Email,
                Contacto = @Contacto,
                RegimenFiscalSAT = @RegimenFiscalSAT,
                UsoCFDI_Clave = @UsoCFDI_Clave,
                LimiteCredito = @LimiteCredito,
                DiasCredito = @DiasCredito,
                Estatus = @Estatus,
                FechaModificacion = GETDATE()
            WHERE ClienteId = @ClienteId
        END

        SELECT @ClienteId AS ClienteId
    END TRY
    BEGIN CATCH
        EXEC sp_RegistrarError NULL, 'Clientes', 'sp_Clientes_Guardar',
            @@ERROR, ERROR_MESSAGE(), ERROR_LINE(), NULL
        THROW
    END CATCH
END
GO

-- =====================================================================
-- SP PROVEEDORES
-- =====================================================================
CREATE OR ALTER PROCEDURE sp_Proveedores_Listar
    @Estatus VARCHAR(1) = NULL,
    @Busqueda VARCHAR(100) = NULL
AS
BEGIN
    SELECT p.*, rf.Descripcion AS RegimenFiscalDesc
    FROM Proveedores p
    LEFT JOIN Sat_RegimenFiscal rf ON p.RegimenFiscalSAT = rf.Clave
    WHERE (@Estatus IS NULL OR p.Estatus = @Estatus)
    AND (@Busqueda IS NULL OR p.NombreComercial LIKE '%' + @Busqueda + '%'
         OR p.RazonSocial LIKE '%' + @Busqueda + '%' OR p.RFC LIKE '%' + @Busqueda + '%')
    ORDER BY p.NombreComercial
END
GO

CREATE OR ALTER PROCEDURE sp_Proveedores_Guardar
    @ProveedorId INT = NULL OUTPUT,
    @Codigo VARCHAR(20),
    @NombreComercial VARCHAR(300),
    @RazonSocial VARCHAR(300),
    @RFC VARCHAR(13),
    @Calle VARCHAR(200) = NULL,
    @NumeroExterior VARCHAR(50) = NULL,
    @NumeroInterior VARCHAR(50) = NULL,
    @Colonia VARCHAR(200) = NULL,
    @CodigoPostal VARCHAR(5) = NULL,
    @Localidad VARCHAR(200) = NULL,
    @Municipio VARCHAR(200) = NULL,
    @Estado VARCHAR(100) = NULL,
    @Telefono VARCHAR(50) = NULL,
    @Email VARCHAR(100) = NULL,
    @Contacto VARCHAR(200) = NULL,
    @RegimenFiscalSAT VARCHAR(3) = NULL,
    @DiasCredito INT = 0,
    @Estatus VARCHAR(1) = 'A'
AS
BEGIN
    SET NOCOUNT ON
    BEGIN TRY
        IF @ProveedorId IS NULL OR @ProveedorId = 0
        BEGIN
            INSERT INTO Proveedores (Codigo, NombreComercial, RazonSocial, RFC, Calle, NumeroExterior,
                NumeroInterior, Colonia, CodigoPostal, Localidad, Municipio, Estado, Telefono, Email,
                Contacto, RegimenFiscalSAT, DiasCredito, Estatus)
            VALUES (@Codigo, @NombreComercial, @RazonSocial, @RFC, @Calle, @NumeroExterior,
                @NumeroInterior, @Colonia, @CodigoPostal, @Localidad, @Municipio, @Estado, @Telefono, @Email,
                @Contacto, @RegimenFiscalSAT, @DiasCredito, @Estatus)

            SET @ProveedorId = SCOPE_IDENTITY()
        END
        ELSE
        BEGIN
            UPDATE Proveedores SET
                Codigo = @Codigo,
                NombreComercial = @NombreComercial,
                RazonSocial = @RazonSocial,
                RFC = @RFC,
                Calle = @Calle,
                NumeroExterior = @NumeroExterior,
                NumeroInterior = @NumeroInterior,
                Colonia = @Colonia,
                CodigoPostal = @CodigoPostal,
                Localidad = @Localidad,
                Municipio = @Municipio,
                Estado = @Estado,
                Telefono = @Telefono,
                Email = @Email,
                Contacto = @Contacto,
                RegimenFiscalSAT = @RegimenFiscalSAT,
                DiasCredito = @DiasCredito,
                Estatus = @Estatus,
                FechaModificacion = GETDATE()
            WHERE ProveedorId = @ProveedorId
        END

        SELECT @ProveedorId AS ProveedorId
    END TRY
    BEGIN CATCH
        EXEC sp_RegistrarError NULL, 'Proveedores', 'sp_Proveedores_Guardar',
            @@ERROR, ERROR_MESSAGE(), ERROR_LINE(), NULL
        THROW
    END CATCH
END
GO

-- =====================================================================
-- SP MARCAS Y SUBMARCAS
-- =====================================================================
CREATE OR ALTER PROCEDURE sp_Marcas_Listar
    @Estatus VARCHAR(1) = NULL
AS
BEGIN
    SELECT * FROM Marcas
    WHERE (@Estatus IS NULL OR Estatus = @Estatus)
    ORDER BY Nombre
END
GO

CREATE OR ALTER PROCEDURE sp_Marcas_Guardar
    @MarcaId INT = NULL OUTPUT,
    @Nombre VARCHAR(100),
    @Descripcion VARCHAR(300) = NULL,
    @Estatus VARCHAR(1) = 'A'
AS
BEGIN
    SET NOCOUNT ON
    IF @MarcaId IS NULL OR @MarcaId = 0
    BEGIN
        INSERT INTO Marcas (Nombre, Descripcion, Estatus)
        VALUES (@Nombre, @Descripcion, @Estatus)
        SET @MarcaId = SCOPE_IDENTITY()
    END
    ELSE
    BEGIN
        UPDATE Marcas SET Nombre = @Nombre, Descripcion = @Descripcion, Estatus = @Estatus
        WHERE MarcaId = @MarcaId
    END
    SELECT @MarcaId AS MarcaId
END
GO

CREATE OR ALTER PROCEDURE sp_SubMarcas_Listar
    @MarcaId INT = NULL,
    @Estatus VARCHAR(1) = NULL
AS
BEGIN
    SELECT sm.*, m.Nombre AS MarcaNombre
    FROM SubMarcas sm
    INNER JOIN Marcas m ON sm.MarcaId = m.MarcaId
    WHERE (@MarcaId IS NULL OR sm.MarcaId = @MarcaId)
    AND (@Estatus IS NULL OR sm.Estatus = @Estatus)
    ORDER BY m.Nombre, sm.Nombre
END
GO

CREATE OR ALTER PROCEDURE sp_SubMarcas_Guardar
    @SubMarcaId INT = NULL OUTPUT,
    @MarcaId INT,
    @Nombre VARCHAR(100),
    @Descripcion VARCHAR(300) = NULL,
    @Estatus VARCHAR(1) = 'A'
AS
BEGIN
    SET NOCOUNT ON
    IF @SubMarcaId IS NULL OR @SubMarcaId = 0
    BEGIN
        INSERT INTO SubMarcas (MarcaId, Nombre, Descripcion, Estatus)
        VALUES (@MarcaId, @Nombre, @Descripcion, @Estatus)
        SET @SubMarcaId = SCOPE_IDENTITY()
    END
    ELSE
    BEGIN
        UPDATE SubMarcas SET MarcaId = @MarcaId, Nombre = @Nombre, Descripcion = @Descripcion, Estatus = @Estatus
        WHERE SubMarcaId = @SubMarcaId
    END
    SELECT @SubMarcaId AS SubMarcaId
END
GO

-- =====================================================================
-- SP ARTÍCULOS
-- =====================================================================
CREATE OR ALTER PROCEDURE sp_Articulos_Listar
    @Estatus VARCHAR(1) = NULL,
    @MarcaId INT = NULL,
    @Busqueda VARCHAR(100) = NULL
AS
BEGIN
    SELECT a.*,
           m.Nombre AS MarcaNombre,
           sm.Nombre AS SubMarcaNombre,
           ps.Descripcion AS ClaveProdServDesc,
           cu.Nombre AS ClaveUnidadDesc
    FROM Articulos a
    LEFT JOIN Marcas m ON a.MarcaId = m.MarcaId
    LEFT JOIN SubMarcas sm ON a.SubMarcaId = sm.SubMarcaId
    INNER JOIN Sat_ClaveProdServ ps ON a.ClaveProdServSAT = ps.Clave
    INNER JOIN Sat_ClaveUnidad cu ON a.ClaveUnidadSAT = cu.Clave
    WHERE (@Estatus IS NULL OR a.Estatus = @Estatus)
    AND (@MarcaId IS NULL OR a.MarcaId = @MarcaId)
    AND (@Busqueda IS NULL OR a.Codigo LIKE '%' + @Busqueda + '%'
         OR a.Descripcion LIKE '%' + @Busqueda + '%')
    ORDER BY a.Descripcion
END
GO

CREATE OR ALTER PROCEDURE sp_Articulos_Obtener
    @ArticuloId INT
AS
BEGIN
    SELECT a.*,
           m.Nombre AS MarcaNombre,
           sm.Nombre AS SubMarcaNombre,
           ps.Descripcion AS ClaveProdServDesc,
           cu.Nombre AS ClaveUnidadDesc
    FROM Articulos a
    LEFT JOIN Marcas m ON a.MarcaId = m.MarcaId
    LEFT JOIN SubMarcas sm ON a.SubMarcaId = sm.SubMarcaId
    INNER JOIN Sat_ClaveProdServ ps ON a.ClaveProdServSAT = ps.Clave
    INNER JOIN Sat_ClaveUnidad cu ON a.ClaveUnidadSAT = cu.Clave
    WHERE a.ArticuloId = @ArticuloId
END
GO

CREATE OR ALTER PROCEDURE sp_Articulos_Guardar
    @ArticuloId INT = NULL OUTPUT,
    @Codigo VARCHAR(50),
    @Descripcion VARCHAR(500),
    @MarcaId INT = NULL,
    @SubMarcaId INT = NULL,
    @UnidadMedida VARCHAR(10),
    @PrecioVenta DECIMAL(18,4) = 0,
    @CostoPromedio DECIMAL(18,4) = 0,
    @Existencia DECIMAL(18,4) = 0,
    @StockMinimo DECIMAL(18,4) = 0,
    @StockMaximo DECIMAL(18,4) = 0,
    @TasaIVA DECIMAL(5,2) = 16,
    @TasaIEPS DECIMAL(5,2) = 0,
    @ClaveProdServSAT VARCHAR(8),
    @ClaveUnidadSAT VARCHAR(3),
    @Estatus VARCHAR(1) = 'A'
AS
BEGIN
    SET NOCOUNT ON
    BEGIN TRY
        IF @ArticuloId IS NULL OR @ArticuloId = 0
        BEGIN
            INSERT INTO Articulos (Codigo, Descripcion, MarcaId, SubMarcaId, UnidadMedida,
                PrecioVenta, CostoPromedio, Existencia, StockMinimo, StockMaximo,
                TasaIVA, TasaIEPS, ClaveProdServSAT, ClaveUnidadSAT, Estatus)
            VALUES (@Codigo, @Descripcion, @MarcaId, @SubMarcaId, @UnidadMedida,
                @PrecioVenta, @CostoPromedio, @Existencia, @StockMinimo, @StockMaximo,
                @TasaIVA, @TasaIEPS, @ClaveProdServSAT, @ClaveUnidadSAT, @Estatus)

            SET @ArticuloId = SCOPE_IDENTITY()
        END
        ELSE
        BEGIN
            UPDATE Articulos SET
                Codigo = @Codigo,
                Descripcion = @Descripcion,
                MarcaId = @MarcaId,
                SubMarcaId = @SubMarcaId,
                UnidadMedida = @UnidadMedida,
                PrecioVenta = @PrecioVenta,
                CostoPromedio = @CostoPromedio,
                Existencia = @Existencia,
                StockMinimo = @StockMinimo,
                StockMaximo = @StockMaximo,
                TasaIVA = @TasaIVA,
                TasaIEPS = @TasaIEPS,
                ClaveProdServSAT = @ClaveProdServSAT,
                ClaveUnidadSAT = @ClaveUnidadSAT,
                Estatus = @Estatus,
                FechaModificacion = GETDATE()
            WHERE ArticuloId = @ArticuloId
        END

        SELECT @ArticuloId AS ArticuloId
    END TRY
    BEGIN CATCH
        EXEC sp_RegistrarError NULL, 'Articulos', 'sp_Articulos_Guardar',
            @@ERROR, ERROR_MESSAGE(), ERROR_LINE(), NULL
        THROW
    END CATCH
END
GO

-- =====================================================================
-- SP SERIES Y FOLIOS
-- =====================================================================
CREATE OR ALTER PROCEDURE sp_SeriesFolios_ObtenerSiguiente
    @TipoDocumento VARCHAR(20),
    @Serie VARCHAR(10),
    @EmpresaId INT,
    @NuevoFolio INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON
    BEGIN TRY
        BEGIN TRANSACTION

        IF NOT EXISTS (SELECT 1 FROM SeriesFolios WHERE TipoDocumento = @TipoDocumento
                       AND Serie = @Serie AND EmpresaId = @EmpresaId)
        BEGIN
            INSERT INTO SeriesFolios (TipoDocumento, Serie, FolioActual, EmpresaId)
            VALUES (@TipoDocumento, @Serie, 1, @EmpresaId)
            SET @NuevoFolio = 1
        END
        ELSE
        BEGIN
            UPDATE SeriesFolios SET FolioActual = FolioActual + 1
            WHERE TipoDocumento = @TipoDocumento AND Serie = @Serie AND EmpresaId = @EmpresaId

            SELECT @NuevoFolio = FolioActual FROM SeriesFolios
            WHERE TipoDocumento = @TipoDocumento AND Serie = @Serie AND EmpresaId = @EmpresaId
        END

        COMMIT TRANSACTION
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        EXEC sp_RegistrarError NULL, 'SeriesFolios', 'sp_SeriesFolios_ObtenerSiguiente',
            @@ERROR, ERROR_MESSAGE(), ERROR_LINE(), NULL
        THROW
    END CATCH
END
GO

-- =====================================================================
-- SP DOCUMENTOS DE VENTAS
-- =====================================================================
CREATE OR ALTER PROCEDURE sp_DocumentosVentas_Listar
    @TipoDocumento VARCHAR(3) = NULL,
    @ClienteId INT = NULL,
    @Estatus VARCHAR(1) = NULL,
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL
AS
BEGIN
    SELECT dv.*,
           c.NombreComercial AS ClienteNombre,
           c.RFC AS ClienteRFC,
           m.Descripcion AS MonedaDesc
    FROM DocumentosVentas dv
    INNER JOIN Clientes c ON dv.ClienteId = c.ClienteId
    INNER JOIN Sat_Moneda m ON dv.MonedaClave = m.Clave
    WHERE (@TipoDocumento IS NULL OR dv.TipoDocumento = @TipoDocumento)
    AND (@ClienteId IS NULL OR dv.ClienteId = @ClienteId)
    AND (@Estatus IS NULL OR dv.Estatus = @Estatus)
    AND (@FechaInicio IS NULL OR dv.Fecha >= @FechaInicio)
    AND (@FechaFin IS NULL OR dv.Fecha <= @FechaFin)
    ORDER BY dv.Fecha DESC, dv.Folio DESC
END
GO

CREATE OR ALTER PROCEDURE sp_DocumentosVentas_Obtener
    @DocumentoVentaId INT
AS
BEGIN
    -- Encabezado
    SELECT dv.*,
           c.NombreComercial AS ClienteNombre,
           c.RazonSocial AS ClienteRazonSocial,
           c.RFC AS ClienteRFC,
           c.CodigoPostal AS ClienteCP,
           c.RegimenFiscalSAT AS ClienteRegimenFiscal,
           c.UsoCFDI_Clave AS ClienteUsoCFDI,
           e.RazonSocial AS EmpresaRazonSocial,
           e.RFC AS EmpresaRFC,
           m.Descripcion AS MonedaDesc,
           fp.Descripcion AS FormaPagoDesc,
           mp.Descripcion AS MetodoPagoDesc
    FROM DocumentosVentas dv
    INNER JOIN Clientes c ON dv.ClienteId = c.ClienteId
    INNER JOIN Empresa e ON dv.EmpresaId = e.EmpresaId
    INNER JOIN Sat_Moneda m ON dv.MonedaClave = m.Clave
    LEFT JOIN Sat_FormaPago fp ON dv.FormaPagoClave = fp.Clave
    LEFT JOIN Sat_MetodoPago mp ON dv.MetodoPagoClave = mp.Clave
    WHERE dv.DocumentoVentaId = @DocumentoVentaId

    -- Detalle
    SELECT dvd.*,
           a.Codigo AS ArticuloCodigo,
           a.UnidadMedida
    FROM DocumentosVentasDetalle dvd
    INNER JOIN Articulos a ON dvd.ArticuloId = a.ArticuloId
    WHERE dvd.DocumentoVentaId = @DocumentoVentaId
    ORDER BY dvd.NumeroLinea
END
GO

CREATE OR ALTER PROCEDURE sp_DocumentosVentas_Guardar
    @DocumentoVentaId INT = NULL OUTPUT,
    @TipoDocumento VARCHAR(3),
    @Serie VARCHAR(10),
    @EmpresaId INT,
    @ClienteId INT,
    @OrigenDocumentoId INT = NULL,
    @OrigenTipoDocumento VARCHAR(3) = NULL,
    @Fecha DATETIME,
    @FechaVencimiento DATETIME = NULL,
    @MonedaClave VARCHAR(3) = 'MXN',
    @TipoCambio DECIMAL(18,6) = 1,
    @FormaPagoClave VARCHAR(2) = NULL,
    @MetodoPagoClave VARCHAR(3) = NULL,
    @CondicionesPago VARCHAR(200) = NULL,
    @Observaciones VARCHAR(500) = NULL,
    @Estatus VARCHAR(1) = 'B',
    @Usuario VARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON
    BEGIN TRY
        BEGIN TRANSACTION

        DECLARE @Folio INT

        IF @DocumentoVentaId IS NULL OR @DocumentoVentaId = 0
        BEGIN
            -- Obtener nuevo folio
            EXEC sp_SeriesFolios_ObtenerSiguiente
                @TipoDocumento = @TipoDocumento,
                @Serie = @Serie,
                @EmpresaId = @EmpresaId,
                @NuevoFolio = @Folio OUTPUT

            INSERT INTO DocumentosVentas (TipoDocumento, Serie, Folio, EmpresaId, ClienteId,
                OrigenDocumentoId, OrigenTipoDocumento, Fecha, FechaVencimiento, MonedaClave,
                TipoCambio, FormaPagoClave, MetodoPagoClave, CondicionesPago, Observaciones,
                Estatus, UsuarioCreacion)
            VALUES (@TipoDocumento, @Serie, @Folio, @EmpresaId, @ClienteId,
                @OrigenDocumentoId, @OrigenTipoDocumento, @Fecha, @FechaVencimiento, @MonedaClave,
                @TipoCambio, @FormaPagoClave, @MetodoPagoClave, @CondicionesPago, @Observaciones,
                @Estatus, @Usuario)

            SET @DocumentoVentaId = SCOPE_IDENTITY()
        END
        ELSE
        BEGIN
            UPDATE DocumentosVentas SET
                ClienteId = @ClienteId,
                Fecha = @Fecha,
                FechaVencimiento = @FechaVencimiento,
                MonedaClave = @MonedaClave,
                TipoCambio = @TipoCambio,
                FormaPagoClave = @FormaPagoClave,
                MetodoPagoClave = @MetodoPagoClave,
                CondicionesPago = @CondicionesPago,
                Observaciones = @Observaciones,
                Estatus = @Estatus,
                FechaModificacion = GETDATE(),
                UsuarioModificacion = @Usuario
            WHERE DocumentoVentaId = @DocumentoVentaId
        END

        COMMIT TRANSACTION
        SELECT @DocumentoVentaId AS DocumentoVentaId
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        EXEC sp_RegistrarError @Usuario, 'Ventas', 'sp_DocumentosVentas_Guardar',
            @@ERROR, ERROR_MESSAGE(), ERROR_LINE(), NULL
        THROW
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE sp_DocumentosVentasDetalle_Guardar
    @DocumentoVentaDetalleId INT = NULL OUTPUT,
    @DocumentoVentaId INT,
    @ArticuloId INT,
    @Cantidad DECIMAL(18,4),
    @PrecioUnitario DECIMAL(18,4),
    @Descuento DECIMAL(18,2) = 0,
    @DescuentoPorcentaje DECIMAL(5,2) = 0,
    @NumeroLinea INT
AS
BEGIN
    SET NOCOUNT ON
    BEGIN TRY
        DECLARE @TasaIVA DECIMAL(5,2), @TasaIEPS DECIMAL(5,2)
        DECLARE @ClaveProdServSAT VARCHAR(8), @ClaveUnidadSAT VARCHAR(3), @Descripcion VARCHAR(500)
        DECLARE @Subtotal DECIMAL(18,2), @IVA DECIMAL(18,2), @IEPS DECIMAL(18,2), @TotalLinea DECIMAL(18,2)

        -- Obtener datos del artículo
        SELECT @TasaIVA = TasaIVA, @TasaIEPS = TasaIEPS,
               @ClaveProdServSAT = ClaveProdServSAT, @ClaveUnidadSAT = ClaveUnidadSAT,
               @Descripcion = Descripcion
        FROM Articulos WHERE ArticuloId = @ArticuloId

        -- Calcular importes
        SET @Subtotal = (@Cantidad * @PrecioUnitario) - @Descuento
        SET @IVA = @Subtotal * (@TasaIVA / 100)
        SET @IEPS = @Subtotal * (@TasaIEPS / 100)
        SET @TotalLinea = @Subtotal + @IVA + @IEPS

        IF @DocumentoVentaDetalleId IS NULL OR @DocumentoVentaDetalleId = 0
        BEGIN
            INSERT INTO DocumentosVentasDetalle (DocumentoVentaId, ArticuloId, Cantidad, PrecioUnitario,
                Descuento, DescuentoPorcentaje, TasaIVA, IVA, TasaIEPS, IEPS, Subtotal, TotalLinea,
                ClaveProdServSAT, ClaveUnidadSAT, Descripcion, NumeroLinea)
            VALUES (@DocumentoVentaId, @ArticuloId, @Cantidad, @PrecioUnitario,
                @Descuento, @DescuentoPorcentaje, @TasaIVA, @IVA, @TasaIEPS, @IEPS, @Subtotal, @TotalLinea,
                @ClaveProdServSAT, @ClaveUnidadSAT, @Descripcion, @NumeroLinea)

            SET @DocumentoVentaDetalleId = SCOPE_IDENTITY()
        END
        ELSE
        BEGIN
            UPDATE DocumentosVentasDetalle SET
                ArticuloId = @ArticuloId, Cantidad = @Cantidad, PrecioUnitario = @PrecioUnitario,
                Descuento = @Descuento, DescuentoPorcentaje = @DescuentoPorcentaje,
                TasaIVA = @TasaIVA, IVA = @IVA, TasaIEPS = @TasaIEPS, IEPS = @IEPS,
                Subtotal = @Subtotal, TotalLinea = @TotalLinea,
                ClaveProdServSAT = @ClaveProdServSAT, ClaveUnidadSAT = @ClaveUnidadSAT,
                Descripcion = @Descripcion, NumeroLinea = @NumeroLinea
            WHERE DocumentoVentaDetalleId = @DocumentoVentaDetalleId
        END

        -- Actualizar totales del documento
        EXEC sp_DocumentosVentas_ActualizarTotales @DocumentoVentaId

        SELECT @DocumentoVentaDetalleId AS DocumentoVentaDetalleId
    END TRY
    BEGIN CATCH
        EXEC sp_RegistrarError NULL, 'Ventas', 'sp_DocumentosVentasDetalle_Guardar',
            @@ERROR, ERROR_MESSAGE(), ERROR_LINE(), NULL
        THROW
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE sp_DocumentosVentas_ActualizarTotales
    @DocumentoVentaId INT
AS
BEGIN
    UPDATE dv SET
        Subtotal = ISNULL(d.Subtotal, 0),
        Descuento = ISNULL(d.Descuento, 0),
        IVA = ISNULL(d.IVA, 0),
        IEPS = ISNULL(d.IEPS, 0),
        Total = ISNULL(d.Total, 0),
        Saldo = ISNULL(d.Total, 0)
    FROM DocumentosVentas dv
    CROSS APPLY (
        SELECT SUM(Subtotal) AS Subtotal, SUM(Descuento) AS Descuento,
               SUM(IVA) AS IVA, SUM(IEPS) AS IEPS, SUM(TotalLinea) AS Total
        FROM DocumentosVentasDetalle WHERE DocumentoVentaId = @DocumentoVentaId
    ) d
    WHERE dv.DocumentoVentaId = @DocumentoVentaId
END
GO

-- SP para convertir documento (COT->PED, PED->REM/FAC)
CREATE OR ALTER PROCEDURE sp_DocumentosVentas_Convertir
    @OrigenDocumentoId INT,
    @NuevoTipoDocumento VARCHAR(3),
    @Serie VARCHAR(10),
    @Usuario VARCHAR(50) = NULL,
    @NuevoDocumentoId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON
    BEGIN TRY
        BEGIN TRANSACTION

        DECLARE @EmpresaId INT, @ClienteId INT, @MonedaClave VARCHAR(3), @TipoCambio DECIMAL(18,6)
        DECLARE @FormaPagoClave VARCHAR(2), @MetodoPagoClave VARCHAR(3), @CondicionesPago VARCHAR(200)
        DECLARE @Observaciones VARCHAR(500), @OrigenTipo VARCHAR(3)

        -- Obtener datos del documento origen
        SELECT @EmpresaId = EmpresaId, @ClienteId = ClienteId, @MonedaClave = MonedaClave,
               @TipoCambio = TipoCambio, @FormaPagoClave = FormaPagoClave, @MetodoPagoClave = MetodoPagoClave,
               @CondicionesPago = CondicionesPago, @Observaciones = Observaciones, @OrigenTipo = TipoDocumento
        FROM DocumentosVentas WHERE DocumentoVentaId = @OrigenDocumentoId

        -- Crear nuevo documento
        EXEC sp_DocumentosVentas_Guardar
            @DocumentoVentaId = @NuevoDocumentoId OUTPUT,
            @TipoDocumento = @NuevoTipoDocumento,
            @Serie = @Serie,
            @EmpresaId = @EmpresaId,
            @ClienteId = @ClienteId,
            @OrigenDocumentoId = @OrigenDocumentoId,
            @OrigenTipoDocumento = @OrigenTipo,
            @Fecha = NULL,
            @MonedaClave = @MonedaClave,
            @TipoCambio = @TipoCambio,
            @FormaPagoClave = @FormaPagoClave,
            @MetodoPagoClave = @MetodoPagoClave,
            @CondicionesPago = @CondicionesPago,
            @Observaciones = @Observaciones,
            @Usuario = @Usuario

        -- Actualizar fecha
        UPDATE DocumentosVentas SET Fecha = GETDATE() WHERE DocumentoVentaId = @NuevoDocumentoId

        -- Copiar detalle
        INSERT INTO DocumentosVentasDetalle (DocumentoVentaId, ArticuloId, Cantidad, PrecioUnitario,
            Descuento, DescuentoPorcentaje, TasaIVA, IVA, TasaIEPS, IEPS, Subtotal, TotalLinea,
            ClaveProdServSAT, ClaveUnidadSAT, Descripcion, NumeroLinea)
        SELECT @NuevoDocumentoId, ArticuloId, Cantidad, PrecioUnitario,
            Descuento, DescuentoPorcentaje, TasaIVA, IVA, TasaIEPS, IEPS, Subtotal, TotalLinea,
            ClaveProdServSAT, ClaveUnidadSAT, Descripcion, NumeroLinea
        FROM DocumentosVentasDetalle WHERE DocumentoVentaId = @OrigenDocumentoId

        -- Actualizar totales
        EXEC sp_DocumentosVentas_ActualizarTotales @NuevoDocumentoId

        COMMIT TRANSACTION
        SELECT @NuevoDocumentoId AS NuevoDocumentoId
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        EXEC sp_RegistrarError @Usuario, 'Ventas', 'sp_DocumentosVentas_Convertir',
            @@ERROR, ERROR_MESSAGE(), ERROR_LINE(), NULL
        THROW
    END CATCH
END
GO

-- =====================================================================
-- SP COBRANZA
-- =====================================================================
CREATE OR ALTER PROCEDURE sp_Cobranza_Registrar
    @CobranzaId INT = NULL OUTPUT,
    @EmpresaId INT,
    @ClienteId INT,
    @Fecha DATETIME,
    @Importe DECIMAL(18,2),
    @FormaPagoClave VARCHAR(2),
    @MetodoPagoClave VARCHAR(3) = NULL,
    @Referencia VARCHAR(100) = NULL,
    @Observaciones VARCHAR(500) = NULL,
    @Usuario VARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON
    BEGIN TRY
        INSERT INTO Cobranzas (EmpresaId, ClienteId, Fecha, Importe, FormaPagoClave,
            MetodoPagoClave, Referencia, Observaciones, UsuarioCreacion)
        VALUES (@EmpresaId, @ClienteId, @Fecha, @Importe, @FormaPagoClave,
            @MetodoPagoClave, @Referencia, @Observaciones, @Usuario)

        SET @CobranzaId = SCOPE_IDENTITY()
        SELECT @CobranzaId AS CobranzaId
    END TRY
    BEGIN CATCH
        EXEC sp_RegistrarError @Usuario, 'Cobranza', 'sp_Cobranza_Registrar',
            @@ERROR, ERROR_MESSAGE(), ERROR_LINE(), NULL
        THROW
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE sp_CobranzaDetalle_Aplicar
    @CobranzaId INT,
    @DocumentoVentaId INT,
    @ImporteAplicado DECIMAL(18,2)
AS
BEGIN
    SET NOCOUNT ON
    BEGIN TRY
        BEGIN TRANSACTION

        DECLARE @SaldoAntes DECIMAL(18,2), @SaldoDespues DECIMAL(18,2)

        -- Obtener saldo actual
        SELECT @SaldoAntes = Saldo FROM DocumentosVentas WHERE DocumentoVentaId = @DocumentoVentaId
        SET @SaldoDespues = @SaldoAntes - @ImporteAplicado

        -- Registrar aplicación
        INSERT INTO CobranzasDetalle (CobranzaId, DocumentoVentaId, ImporteAplicado, SaldoAntes, SaldoDespues)
        VALUES (@CobranzaId, @DocumentoVentaId, @ImporteAplicado, @SaldoAntes, @SaldoDespues)

        -- Actualizar saldo del documento
        UPDATE DocumentosVentas SET
            Saldo = @SaldoDespues,
            Estatus = CASE WHEN @SaldoDespues = 0 THEN 'P' ELSE 'A' END
        WHERE DocumentoVentaId = @DocumentoVentaId

        COMMIT TRANSACTION
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        EXEC sp_RegistrarError NULL, 'Cobranza', 'sp_CobranzaDetalle_Aplicar',
            @@ERROR, ERROR_MESSAGE(), ERROR_LINE(), NULL
        THROW
    END CATCH
END
GO

-- Documentos pendientes de cobro
CREATE OR ALTER PROCEDURE sp_Cobranza_DocumentosPendientes
    @ClienteId INT
AS
BEGIN
    SELECT dv.DocumentoVentaId, dv.TipoDocumento, dv.Serie, dv.Folio, dv.Fecha,
           dv.Total, dv.Saldo, dv.FechaVencimiento
    FROM DocumentosVentas dv
    WHERE dv.ClienteId = @ClienteId
    AND dv.TipoDocumento IN ('FAC', 'REM')
    AND dv.Saldo > 0
    AND dv.Estatus NOT IN ('C')
    ORDER BY dv.Fecha
END
GO

-- =====================================================================
-- SP CFDI
-- =====================================================================
CREATE OR ALTER PROCEDURE sp_CFDI_Crear
    @CFDIId INT = NULL OUTPUT,
    @DocumentoVentaId INT
AS
BEGIN
    SET NOCOUNT ON
    BEGIN TRY
        DECLARE @EmpresaId INT, @ClienteId INT
        DECLARE @Serie VARCHAR(10), @Folio INT, @FormaPago VARCHAR(2), @MetodoPago VARCHAR(3)
        DECLARE @Moneda VARCHAR(3), @TipoCambio DECIMAL(18,6), @CondicionesPago VARCHAR(200)
        DECLARE @Subtotal DECIMAL(18,2), @Descuento DECIMAL(18,2), @Total DECIMAL(18,2)

        -- Datos del documento
        SELECT @EmpresaId = EmpresaId, @ClienteId = ClienteId, @Serie = Serie, @Folio = Folio,
               @FormaPago = ISNULL(FormaPagoClave, '99'), @MetodoPago = ISNULL(MetodoPagoClave, 'PUE'),
               @Moneda = MonedaClave, @TipoCambio = TipoCambio, @CondicionesPago = CondicionesPago,
               @Subtotal = Subtotal, @Descuento = Descuento, @Total = Total
        FROM DocumentosVentas WHERE DocumentoVentaId = @DocumentoVentaId

        -- Datos empresa
        DECLARE @EmisorRFC VARCHAR(13), @EmisorNombre VARCHAR(300), @EmisorRegimen VARCHAR(3), @LugarExp VARCHAR(5)
        SELECT @EmisorRFC = RFC, @EmisorNombre = RazonSocial, @EmisorRegimen = RegimenFiscalSAT, @LugarExp = CodigoPostal
        FROM Empresa WHERE EmpresaId = @EmpresaId

        -- Datos cliente
        DECLARE @ReceptorRFC VARCHAR(13), @ReceptorNombre VARCHAR(300), @ReceptorRegimen VARCHAR(3)
        DECLARE @ReceptorCP VARCHAR(5), @ReceptorUsoCFDI VARCHAR(4)
        SELECT @ReceptorRFC = RFC, @ReceptorNombre = RazonSocial, @ReceptorRegimen = RegimenFiscalSAT,
               @ReceptorCP = CodigoPostal, @ReceptorUsoCFDI = UsoCFDI_Clave
        FROM Clientes WHERE ClienteId = @ClienteId

        INSERT INTO CFDI_Facturas (DocumentoVentaId, Serie, Folio, Fecha, FormaPago, MetodoPago,
            LugarExpedicion, Moneda, TipoCambio, CondicionesPago, Subtotal, Descuento, Total,
            EmisorRFC, EmisorNombre, EmisorRegimenFiscal, ReceptorRFC, ReceptorNombre,
            ReceptorRegimenFiscal, ReceptorDomicilioFiscal, ReceptorUsoCFDI)
        VALUES (@DocumentoVentaId, @Serie, CAST(@Folio AS VARCHAR), GETDATE(), @FormaPago, @MetodoPago,
            @LugarExp, @Moneda, @TipoCambio, @CondicionesPago, @Subtotal, @Descuento, @Total,
            @EmisorRFC, @EmisorNombre, @EmisorRegimen, @ReceptorRFC, @ReceptorNombre,
            @ReceptorRegimen, @ReceptorCP, @ReceptorUsoCFDI)

        SET @CFDIId = SCOPE_IDENTITY()
        SELECT @CFDIId AS CFDIId
    END TRY
    BEGIN CATCH
        EXEC sp_RegistrarError NULL, 'CFDI', 'sp_CFDI_Crear',
            @@ERROR, ERROR_MESSAGE(), ERROR_LINE(), NULL
        THROW
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE sp_CFDI_ActualizarTimbrado
    @CFDIId INT,
    @UUID VARCHAR(36),
    @FechaTimbrado DATETIME,
    @SelloCFD TEXT,
    @SelloSAT TEXT,
    @NoCertificadoSAT VARCHAR(20),
    @CadenaOriginal TEXT,
    @XMLTimbrado TEXT
AS
BEGIN
    UPDATE CFDI_Facturas SET
        UUID = @UUID,
        FechaTimbrado = @FechaTimbrado,
        SelloCFD = @SelloCFD,
        SelloSAT = @SelloSAT,
        NoCertificadoSAT = @NoCertificadoSAT,
        CadenaOriginal = @CadenaOriginal,
        XMLTimbrado = @XMLTimbrado,
        EstatusCFDI = 'T',
        FechaModificacion = GETDATE()
    WHERE CFDIId = @CFDIId
END
GO

PRINT 'Stored Procedures creados exitosamente'
GO
