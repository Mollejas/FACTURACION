' =====================================================================
' Capa de Acceso a Datos - Documentos de Ventas
' =====================================================================

Imports System.Data
Imports System.Data.SqlClient

Namespace DAL

    Public Class DocumentosVentasDAL

        ''' <summary>
        ''' Lista documentos de ventas con filtros
        ''' </summary>
        Public Shared Function Listar(Optional tipoDocumento As String = Nothing, Optional clienteId As Integer = 0,
                                      Optional estatus As String = Nothing, Optional fechaInicio As DateTime = Nothing,
                                      Optional fechaFin As DateTime = Nothing) As DataTable
            Dim parametros As SqlParameter() = {
                New SqlParameter("@TipoDocumento", If(String.IsNullOrEmpty(tipoDocumento), DBNull.Value, tipoDocumento)),
                New SqlParameter("@ClienteId", If(clienteId = 0, DBNull.Value, clienteId)),
                New SqlParameter("@Estatus", If(String.IsNullOrEmpty(estatus), DBNull.Value, estatus)),
                New SqlParameter("@FechaInicio", If(fechaInicio = DateTime.MinValue, DBNull.Value, fechaInicio)),
                New SqlParameter("@FechaFin", If(fechaFin = DateTime.MinValue, DBNull.Value, fechaFin))
            }
            Return ConexionDB.EjecutarSP_DataTable("sp_DocumentosVentas_Listar", parametros)
        End Function

        ''' <summary>
        ''' Obtiene un documento con su detalle
        ''' </summary>
        Public Shared Function Obtener(documentoVentaId As Integer) As DataSet
            Dim parametros As SqlParameter() = {
                New SqlParameter("@DocumentoVentaId", documentoVentaId)
            }
            Return ConexionDB.EjecutarSP_DataSet("sp_DocumentosVentas_Obtener", parametros)
        End Function

        ''' <summary>
        ''' Guarda encabezado del documento
        ''' </summary>
        Public Shared Function Guardar(documentoVentaId As Integer, tipoDocumento As String, serie As String,
                                       empresaId As Integer, clienteId As Integer, origenDocumentoId As Integer,
                                       origenTipoDocumento As String, fecha As DateTime, fechaVencimiento As DateTime,
                                       monedaClave As String, tipoCambio As Decimal, formaPagoClave As String,
                                       metodoPagoClave As String, condicionesPago As String, observaciones As String,
                                       estatus As String, usuario As String) As Integer

            Dim paramDocumentoId As New SqlParameter("@DocumentoVentaId", SqlDbType.Int)
            paramDocumentoId.Direction = ParameterDirection.InputOutput
            If documentoVentaId = 0 Then
                paramDocumentoId.Value = DBNull.Value
            Else
                paramDocumentoId.Value = documentoVentaId
            End If

            Dim parametros As SqlParameter() = {
                paramDocumentoId,
                New SqlParameter("@TipoDocumento", tipoDocumento),
                New SqlParameter("@Serie", serie),
                New SqlParameter("@EmpresaId", empresaId),
                New SqlParameter("@ClienteId", clienteId),
                New SqlParameter("@OrigenDocumentoId", If(origenDocumentoId = 0, DBNull.Value, origenDocumentoId)),
                New SqlParameter("@OrigenTipoDocumento", If(String.IsNullOrEmpty(origenTipoDocumento), DBNull.Value, origenTipoDocumento)),
                New SqlParameter("@Fecha", fecha),
                New SqlParameter("@FechaVencimiento", If(fechaVencimiento = DateTime.MinValue, DBNull.Value, fechaVencimiento)),
                New SqlParameter("@MonedaClave", monedaClave),
                New SqlParameter("@TipoCambio", tipoCambio),
                New SqlParameter("@FormaPagoClave", If(String.IsNullOrEmpty(formaPagoClave), DBNull.Value, formaPagoClave)),
                New SqlParameter("@MetodoPagoClave", If(String.IsNullOrEmpty(metodoPagoClave), DBNull.Value, metodoPagoClave)),
                New SqlParameter("@CondicionesPago", If(String.IsNullOrEmpty(condicionesPago), DBNull.Value, condicionesPago)),
                New SqlParameter("@Observaciones", If(String.IsNullOrEmpty(observaciones), DBNull.Value, observaciones)),
                New SqlParameter("@Estatus", estatus),
                New SqlParameter("@Usuario", If(String.IsNullOrEmpty(usuario), DBNull.Value, usuario))
            }

            ConexionDB.EjecutarSP_ConOutput("sp_DocumentosVentas_Guardar", parametros)
            Return Convert.ToInt32(paramDocumentoId.Value)
        End Function

        ''' <summary>
        ''' Guarda detalle del documento
        ''' </summary>
        Public Shared Function GuardarDetalle(detalleId As Integer, documentoVentaId As Integer, articuloId As Integer,
                                              cantidad As Decimal, precioUnitario As Decimal, descuento As Decimal,
                                              descuentoPorcentaje As Decimal, numeroLinea As Integer) As Integer

            Dim paramDetalleId As New SqlParameter("@DocumentoVentaDetalleId", SqlDbType.Int)
            paramDetalleId.Direction = ParameterDirection.InputOutput
            If detalleId = 0 Then
                paramDetalleId.Value = DBNull.Value
            Else
                paramDetalleId.Value = detalleId
            End If

            Dim parametros As SqlParameter() = {
                paramDetalleId,
                New SqlParameter("@DocumentoVentaId", documentoVentaId),
                New SqlParameter("@ArticuloId", articuloId),
                New SqlParameter("@Cantidad", cantidad),
                New SqlParameter("@PrecioUnitario", precioUnitario),
                New SqlParameter("@Descuento", descuento),
                New SqlParameter("@DescuentoPorcentaje", descuentoPorcentaje),
                New SqlParameter("@NumeroLinea", numeroLinea)
            }

            ConexionDB.EjecutarSP_ConOutput("sp_DocumentosVentasDetalle_Guardar", parametros)
            Return Convert.ToInt32(paramDetalleId.Value)
        End Function

        ''' <summary>
        ''' Elimina línea de detalle
        ''' </summary>
        Public Shared Sub EliminarDetalle(detalleId As Integer, documentoVentaId As Integer)
            Dim sql As String = "DELETE FROM DocumentosVentasDetalle WHERE DocumentoVentaDetalleId = @DetalleId; " &
                               "EXEC sp_DocumentosVentas_ActualizarTotales @DocumentoVentaId"

            Using conn As SqlConnection = ConexionDB.ObtenerConexion()
                conn.Open()
                Using cmd As New SqlCommand(sql, conn)
                    cmd.Parameters.AddWithValue("@DetalleId", detalleId)
                    cmd.Parameters.AddWithValue("@DocumentoVentaId", documentoVentaId)
                    cmd.ExecuteNonQuery()
                End Using
            End Using
        End Sub

        ''' <summary>
        ''' Convierte documento (COT->PED, PED->REM/FAC)
        ''' </summary>
        Public Shared Function Convertir(origenDocumentoId As Integer, nuevoTipoDocumento As String,
                                         serie As String, usuario As String) As Integer

            Dim paramNuevoId As New SqlParameter("@NuevoDocumentoId", SqlDbType.Int)
            paramNuevoId.Direction = ParameterDirection.Output

            Dim parametros As SqlParameter() = {
                New SqlParameter("@OrigenDocumentoId", origenDocumentoId),
                New SqlParameter("@NuevoTipoDocumento", nuevoTipoDocumento),
                New SqlParameter("@Serie", serie),
                New SqlParameter("@Usuario", If(String.IsNullOrEmpty(usuario), DBNull.Value, usuario)),
                paramNuevoId
            }

            ConexionDB.EjecutarSP_ConOutput("sp_DocumentosVentas_Convertir", parametros)
            Return Convert.ToInt32(paramNuevoId.Value)
        End Function

        ''' <summary>
        ''' Cambia estatus del documento
        ''' </summary>
        Public Shared Sub CambiarEstatus(documentoVentaId As Integer, estatus As String)
            Dim sql As String = "UPDATE DocumentosVentas SET Estatus = @Estatus, FechaModificacion = GETDATE() WHERE DocumentoVentaId = @DocumentoVentaId"

            Using conn As SqlConnection = ConexionDB.ObtenerConexion()
                conn.Open()
                Using cmd As New SqlCommand(sql, conn)
                    cmd.Parameters.AddWithValue("@Estatus", estatus)
                    cmd.Parameters.AddWithValue("@DocumentoVentaId", documentoVentaId)
                    cmd.ExecuteNonQuery()
                End Using
            End Using
        End Sub

    End Class

    ' =====================================================================
    ' Capa de Acceso a Datos - Cobranza
    ' =====================================================================

    Public Class CobranzaDAL

        Public Shared Function Registrar(empresaId As Integer, clienteId As Integer, fecha As DateTime,
                                         importe As Decimal, formaPagoClave As String, metodoPagoClave As String,
                                         referencia As String, observaciones As String, usuario As String) As Integer

            Dim paramCobranzaId As New SqlParameter("@CobranzaId", SqlDbType.Int)
            paramCobranzaId.Direction = ParameterDirection.Output

            Dim parametros As SqlParameter() = {
                paramCobranzaId,
                New SqlParameter("@EmpresaId", empresaId),
                New SqlParameter("@ClienteId", clienteId),
                New SqlParameter("@Fecha", fecha),
                New SqlParameter("@Importe", importe),
                New SqlParameter("@FormaPagoClave", formaPagoClave),
                New SqlParameter("@MetodoPagoClave", If(String.IsNullOrEmpty(metodoPagoClave), DBNull.Value, metodoPagoClave)),
                New SqlParameter("@Referencia", If(String.IsNullOrEmpty(referencia), DBNull.Value, referencia)),
                New SqlParameter("@Observaciones", If(String.IsNullOrEmpty(observaciones), DBNull.Value, observaciones)),
                New SqlParameter("@Usuario", If(String.IsNullOrEmpty(usuario), DBNull.Value, usuario))
            }

            ConexionDB.EjecutarSP_ConOutput("sp_Cobranza_Registrar", parametros)
            Return Convert.ToInt32(paramCobranzaId.Value)
        End Function

        Public Shared Sub AplicarPago(cobranzaId As Integer, documentoVentaId As Integer, importeAplicado As Decimal)
            Dim parametros As SqlParameter() = {
                New SqlParameter("@CobranzaId", cobranzaId),
                New SqlParameter("@DocumentoVentaId", documentoVentaId),
                New SqlParameter("@ImporteAplicado", importeAplicado)
            }
            ConexionDB.EjecutarSP_NonQuery("sp_CobranzaDetalle_Aplicar", parametros)
        End Sub

        Public Shared Function ObtenerDocumentosPendientes(clienteId As Integer) As DataTable
            Dim parametros As SqlParameter() = {
                New SqlParameter("@ClienteId", clienteId)
            }
            Return ConexionDB.EjecutarSP_DataTable("sp_Cobranza_DocumentosPendientes", parametros)
        End Function

    End Class

    ' =====================================================================
    ' Capa de Acceso a Datos - CFDI
    ' =====================================================================

    Public Class CFDIDAL

        Public Shared Function Crear(documentoVentaId As Integer) As Integer
            Dim paramCFDIId As New SqlParameter("@CFDIId", SqlDbType.Int)
            paramCFDIId.Direction = ParameterDirection.Output

            Dim parametros As SqlParameter() = {
                paramCFDIId,
                New SqlParameter("@DocumentoVentaId", documentoVentaId)
            }

            ConexionDB.EjecutarSP_ConOutput("sp_CFDI_Crear", parametros)
            Return Convert.ToInt32(paramCFDIId.Value)
        End Function

        Public Shared Sub ActualizarTimbrado(cfdiId As Integer, uuid As String, fechaTimbrado As DateTime,
                                             selloCFD As String, selloSAT As String, noCertificadoSAT As String,
                                             cadenaOriginal As String, xmlTimbrado As String)
            Dim parametros As SqlParameter() = {
                New SqlParameter("@CFDIId", cfdiId),
                New SqlParameter("@UUID", uuid),
                New SqlParameter("@FechaTimbrado", fechaTimbrado),
                New SqlParameter("@SelloCFD", selloCFD),
                New SqlParameter("@SelloSAT", selloSAT),
                New SqlParameter("@NoCertificadoSAT", noCertificadoSAT),
                New SqlParameter("@CadenaOriginal", cadenaOriginal),
                New SqlParameter("@XMLTimbrado", xmlTimbrado)
            }
            ConexionDB.EjecutarSP_NonQuery("sp_CFDI_ActualizarTimbrado", parametros)
        End Sub

        Public Shared Function ObtenerPorDocumento(documentoVentaId As Integer) As DataTable
            Dim sql As String = "SELECT * FROM CFDI_Facturas WHERE DocumentoVentaId = @DocumentoVentaId"

            Using conn As SqlConnection = ConexionDB.ObtenerConexion()
                Using cmd As New SqlCommand(sql, conn)
                    cmd.Parameters.AddWithValue("@DocumentoVentaId", documentoVentaId)
                    Using da As New SqlDataAdapter(cmd)
                        Dim dt As New DataTable()
                        da.Fill(dt)
                        Return dt
                    End Using
                End Using
            End Using
        End Function

        Public Shared Sub GuardarXML(cfdiId As Integer, xmlGenerado As String)
            Dim sql As String = "UPDATE CFDI_Facturas SET XMLGenerado = @XMLGenerado WHERE CFDIId = @CFDIId"

            Using conn As SqlConnection = ConexionDB.ObtenerConexion()
                conn.Open()
                Using cmd As New SqlCommand(sql, conn)
                    cmd.Parameters.AddWithValue("@XMLGenerado", xmlGenerado)
                    cmd.Parameters.AddWithValue("@CFDIId", cfdiId)
                    cmd.ExecuteNonQuery()
                End Using
            End Using
        End Sub

    End Class

End Namespace
