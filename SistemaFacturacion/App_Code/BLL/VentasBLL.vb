' =====================================================================
' Capa de Negocio - Ventas
' Sistema de Facturación CFDI 4.0
' =====================================================================

Imports System.Data
Imports System.Configuration
Imports DAL

Namespace BLL

    ''' <summary>
    ''' Lógica de negocio para el módulo de ventas
    ''' </summary>
    Public Class VentasBLL

        Private Shared _empresaId As Integer = Convert.ToInt32(ConfigurationManager.AppSettings("EmpresaId"))

        ''' <summary>
        ''' Obtiene lista de documentos de ventas
        ''' </summary>
        Public Shared Function ObtenerDocumentos(Optional tipoDocumento As String = Nothing, Optional clienteId As Integer = 0,
                                                 Optional estatus As String = Nothing, Optional fechaInicio As DateTime = Nothing,
                                                 Optional fechaFin As DateTime = Nothing) As DataTable
            Return DocumentosVentasDAL.Listar(tipoDocumento, clienteId, estatus, fechaInicio, fechaFin)
        End Function

        ''' <summary>
        ''' Obtiene un documento con su detalle
        ''' </summary>
        Public Shared Function ObtenerDocumento(documentoVentaId As Integer) As DataSet
            Return DocumentosVentasDAL.Obtener(documentoVentaId)
        End Function

        ''' <summary>
        ''' Crea un nuevo documento de venta
        ''' </summary>
        Public Shared Function CrearDocumento(tipoDocumento As String, clienteId As Integer, fecha As DateTime,
                                              Optional monedaClave As String = "MXN", Optional tipoCambio As Decimal = 1,
                                              Optional formaPagoClave As String = "99", Optional metodoPagoClave As String = "PUE",
                                              Optional condicionesPago As String = "", Optional observaciones As String = "",
                                              Optional usuario As String = "") As Integer

            Dim serie As String = ObtenerSerie(tipoDocumento)

            Return DocumentosVentasDAL.Guardar(0, tipoDocumento, serie, _empresaId, clienteId, 0, "",
                                               fecha, DateTime.MinValue, monedaClave, tipoCambio,
                                               formaPagoClave, metodoPagoClave, condicionesPago, observaciones, "B", usuario)
        End Function

        ''' <summary>
        ''' Actualiza un documento existente
        ''' </summary>
        Public Shared Function ActualizarDocumento(documentoVentaId As Integer, clienteId As Integer, fecha As DateTime,
                                                   fechaVencimiento As DateTime, monedaClave As String, tipoCambio As Decimal,
                                                   formaPagoClave As String, metodoPagoClave As String,
                                                   condicionesPago As String, observaciones As String, usuario As String) As Integer

            Dim ds As DataSet = DocumentosVentasDAL.Obtener(documentoVentaId)
            If ds.Tables.Count > 0 AndAlso ds.Tables(0).Rows.Count > 0 Then
                Dim row As DataRow = ds.Tables(0).Rows(0)
                Return DocumentosVentasDAL.Guardar(documentoVentaId, row("TipoDocumento").ToString(), row("Serie").ToString(),
                                                   Convert.ToInt32(row("EmpresaId")), clienteId, 0, "",
                                                   fecha, fechaVencimiento, monedaClave, tipoCambio,
                                                   formaPagoClave, metodoPagoClave, condicionesPago, observaciones, row("Estatus").ToString(), usuario)
            End If
            Return 0
        End Function

        ''' <summary>
        ''' Agrega línea de detalle al documento
        ''' </summary>
        Public Shared Function AgregarDetalle(documentoVentaId As Integer, articuloId As Integer, cantidad As Decimal,
                                              precioUnitario As Decimal, Optional descuento As Decimal = 0,
                                              Optional descuentoPorcentaje As Decimal = 0) As Integer
            ' Obtener siguiente número de línea
            Dim ds As DataSet = DocumentosVentasDAL.Obtener(documentoVentaId)
            Dim numeroLinea As Integer = 1
            If ds.Tables.Count > 1 Then
                numeroLinea = ds.Tables(1).Rows.Count + 1
            End If

            Return DocumentosVentasDAL.GuardarDetalle(0, documentoVentaId, articuloId, cantidad, precioUnitario,
                                                      descuento, descuentoPorcentaje, numeroLinea)
        End Function

        ''' <summary>
        ''' Elimina línea de detalle
        ''' </summary>
        Public Shared Sub EliminarDetalle(detalleId As Integer, documentoVentaId As Integer)
            DocumentosVentasDAL.EliminarDetalle(detalleId, documentoVentaId)
        End Sub

        ''' <summary>
        ''' Emite el documento (cambia estatus de Borrador a Emitido)
        ''' </summary>
        Public Shared Sub EmitirDocumento(documentoVentaId As Integer)
            DocumentosVentasDAL.CambiarEstatus(documentoVentaId, "E")
        End Sub

        ''' <summary>
        ''' Cancela el documento
        ''' </summary>
        Public Shared Sub CancelarDocumento(documentoVentaId As Integer)
            DocumentosVentasDAL.CambiarEstatus(documentoVentaId, "C")
        End Sub

        ''' <summary>
        ''' Convierte documento de un tipo a otro
        ''' COT -> PED, PED -> REM o FAC
        ''' </summary>
        Public Shared Function ConvertirDocumento(origenDocumentoId As Integer, nuevoTipoDocumento As String,
                                                  Optional usuario As String = "") As Integer
            Dim serie As String = ObtenerSerie(nuevoTipoDocumento)
            Return DocumentosVentasDAL.Convertir(origenDocumentoId, nuevoTipoDocumento, serie, usuario)
        End Function

        ''' <summary>
        ''' Obtiene la serie según el tipo de documento
        ''' </summary>
        Private Shared Function ObtenerSerie(tipoDocumento As String) As String
            Select Case tipoDocumento
                Case "COT"
                    Return ConfigurationManager.AppSettings("SerieCotizacion")
                Case "PED"
                    Return ConfigurationManager.AppSettings("SeriePedido")
                Case "REM"
                    Return ConfigurationManager.AppSettings("SerieRemision")
                Case "FAC"
                    Return ConfigurationManager.AppSettings("SerieFactura")
                Case Else
                    Return "A"
            End Select
        End Function

        ''' <summary>
        ''' Genera factura a partir de pedido (convierte PED a FAC)
        ''' </summary>
        Public Shared Function GenerarFacturaDePedido(pedidoId As Integer, Optional usuario As String = "") As Integer
            ' Convertir pedido a factura
            Dim facturaId As Integer = ConvertirDocumento(pedidoId, "FAC", usuario)

            If facturaId > 0 Then
                ' Crear registro CFDI
                CFDIDAL.Crear(facturaId)
            End If

            Return facturaId
        End Function

        ''' <summary>
        ''' Genera remisión a partir de pedido
        ''' </summary>
        Public Shared Function GenerarRemisionDePedido(pedidoId As Integer, Optional usuario As String = "") As Integer
            Return ConvertirDocumento(pedidoId, "REM", usuario)
        End Function

    End Class

    ''' <summary>
    ''' Lógica de negocio para catálogos
    ''' </summary>
    Public Class CatalogosBLL

        ' ========== CLIENTES ==========

        Public Shared Function ObtenerClientes(Optional estatus As String = "A", Optional busqueda As String = Nothing) As DataTable
            Return ClientesDAL.Listar(estatus, busqueda)
        End Function

        Public Shared Function ObtenerCliente(clienteId As Integer) As DataTable
            Return ClientesDAL.Obtener(clienteId)
        End Function

        Public Shared Function GuardarCliente(clienteId As Integer, codigo As String, nombreComercial As String,
                                              razonSocial As String, rfc As String, calle As String,
                                              numeroExterior As String, numeroInterior As String, colonia As String,
                                              codigoPostal As String, localidad As String, municipio As String,
                                              estado As String, telefono As String, email As String, contacto As String,
                                              regimenFiscalSAT As String, usoCFDI_Clave As String,
                                              limiteCredito As Decimal, diasCredito As Integer, estatus As String) As Integer

            ' Validaciones
            If String.IsNullOrEmpty(rfc) OrElse rfc.Length < 12 OrElse rfc.Length > 13 Then
                Throw New Exception("El RFC debe tener entre 12 y 13 caracteres")
            End If

            If String.IsNullOrEmpty(codigoPostal) OrElse codigoPostal.Length <> 5 Then
                Throw New Exception("El código postal debe tener 5 dígitos")
            End If

            If String.IsNullOrEmpty(regimenFiscalSAT) Then
                Throw New Exception("Debe seleccionar un régimen fiscal")
            End If

            If String.IsNullOrEmpty(usoCFDI_Clave) Then
                Throw New Exception("Debe seleccionar un uso de CFDI")
            End If

            Return ClientesDAL.Guardar(clienteId, codigo, nombreComercial, razonSocial, rfc, calle,
                                       numeroExterior, numeroInterior, colonia, codigoPostal, localidad,
                                       municipio, estado, telefono, email, contacto, regimenFiscalSAT,
                                       usoCFDI_Clave, limiteCredito, diasCredito, estatus)
        End Function

        ' ========== ARTÍCULOS ==========

        Public Shared Function ObtenerArticulos(Optional estatus As String = "A", Optional marcaId As Integer = 0, Optional busqueda As String = Nothing) As DataTable
            Return ArticulosDAL.Listar(estatus, marcaId, busqueda)
        End Function

        Public Shared Function ObtenerArticulo(articuloId As Integer) As DataTable
            Return ArticulosDAL.Obtener(articuloId)
        End Function

        Public Shared Function GuardarArticulo(articuloId As Integer, codigo As String, descripcion As String,
                                               marcaId As Integer, subMarcaId As Integer, unidadMedida As String,
                                               precioVenta As Decimal, costoPromedio As Decimal, existencia As Decimal,
                                               stockMinimo As Decimal, stockMaximo As Decimal, tasaIVA As Decimal,
                                               tasaIEPS As Decimal, claveProdServSAT As String, claveUnidadSAT As String,
                                               estatus As String) As Integer

            ' Validaciones
            If String.IsNullOrEmpty(codigo) Then
                Throw New Exception("El código del artículo es obligatorio")
            End If

            If String.IsNullOrEmpty(claveProdServSAT) Then
                Throw New Exception("Debe seleccionar una clave de producto/servicio SAT")
            End If

            If String.IsNullOrEmpty(claveUnidadSAT) Then
                Throw New Exception("Debe seleccionar una clave de unidad SAT")
            End If

            Return ArticulosDAL.Guardar(articuloId, codigo, descripcion, marcaId, subMarcaId, unidadMedida,
                                        precioVenta, costoPromedio, existencia, stockMinimo, stockMaximo,
                                        tasaIVA, tasaIEPS, claveProdServSAT, claveUnidadSAT, estatus)
        End Function

        ' ========== MARCAS ==========

        Public Shared Function ObtenerMarcas(Optional estatus As String = "A") As DataTable
            Return MarcasDAL.Listar(estatus)
        End Function

        Public Shared Function GuardarMarca(marcaId As Integer, nombre As String, descripcion As String, estatus As String) As Integer
            If String.IsNullOrEmpty(nombre) Then
                Throw New Exception("El nombre de la marca es obligatorio")
            End If
            Return MarcasDAL.Guardar(marcaId, nombre, descripcion, estatus)
        End Function

        ' ========== SUBMARCAS ==========

        Public Shared Function ObtenerSubMarcas(Optional marcaId As Integer = 0, Optional estatus As String = "A") As DataTable
            Return SubMarcasDAL.Listar(marcaId, estatus)
        End Function

        Public Shared Function GuardarSubMarca(subMarcaId As Integer, marcaId As Integer, nombre As String, descripcion As String, estatus As String) As Integer
            If marcaId = 0 Then
                Throw New Exception("Debe seleccionar una marca")
            End If
            If String.IsNullOrEmpty(nombre) Then
                Throw New Exception("El nombre de la submarca es obligatorio")
            End If
            Return SubMarcasDAL.Guardar(subMarcaId, marcaId, nombre, descripcion, estatus)
        End Function

        ' ========== PROVEEDORES ==========

        Public Shared Function ObtenerProveedores(Optional estatus As String = "A", Optional busqueda As String = Nothing) As DataTable
            Return ProveedoresDAL.Listar(estatus, busqueda)
        End Function

        Public Shared Function GuardarProveedor(proveedorId As Integer, codigo As String, nombreComercial As String,
                                                razonSocial As String, rfc As String, calle As String,
                                                numeroExterior As String, numeroInterior As String, colonia As String,
                                                codigoPostal As String, localidad As String, municipio As String,
                                                estado As String, telefono As String, email As String, contacto As String,
                                                regimenFiscalSAT As String, diasCredito As Integer, estatus As String) As Integer

            If String.IsNullOrEmpty(rfc) OrElse rfc.Length < 12 OrElse rfc.Length > 13 Then
                Throw New Exception("El RFC debe tener entre 12 y 13 caracteres")
            End If

            Return ProveedoresDAL.Guardar(proveedorId, codigo, nombreComercial, razonSocial, rfc, calle,
                                          numeroExterior, numeroInterior, colonia, codigoPostal, localidad,
                                          municipio, estado, telefono, email, contacto, regimenFiscalSAT, diasCredito, estatus)
        End Function

        ' ========== CATÁLOGOS SAT ==========

        Public Shared Function ObtenerRegimenFiscal() As DataTable
            Return CatalogosSATDAL.ObtenerRegimenFiscal()
        End Function

        Public Shared Function ObtenerUsoCFDI() As DataTable
            Return CatalogosSATDAL.ObtenerUsoCFDI()
        End Function

        Public Shared Function ObtenerFormaPago() As DataTable
            Return CatalogosSATDAL.ObtenerFormaPago()
        End Function

        Public Shared Function ObtenerMetodoPago() As DataTable
            Return CatalogosSATDAL.ObtenerMetodoPago()
        End Function

        Public Shared Function ObtenerMoneda() As DataTable
            Return CatalogosSATDAL.ObtenerMoneda()
        End Function

        Public Shared Function ObtenerClaveProdServ(Optional busqueda As String = Nothing) As DataTable
            Return CatalogosSATDAL.ObtenerClaveProdServ(busqueda)
        End Function

        Public Shared Function ObtenerClaveUnidad(Optional busqueda As String = Nothing) As DataTable
            Return CatalogosSATDAL.ObtenerClaveUnidad(busqueda)
        End Function

        Public Shared Function ObtenerEmpresa() As DataTable
            Return CatalogosSATDAL.ObtenerEmpresa()
        End Function

    End Class

End Namespace
