' =====================================================================
' Capa de Acceso a Datos - Artículos
' =====================================================================

Imports System.Data
Imports System.Data.SqlClient

Namespace DAL

    Public Class ArticulosDAL

        Public Shared Function Listar(Optional estatus As String = Nothing, Optional marcaId As Integer = 0, Optional busqueda As String = Nothing) As DataTable
            Dim parametros As SqlParameter() = {
                New SqlParameter("@Estatus", If(String.IsNullOrEmpty(estatus), DBNull.Value, estatus)),
                New SqlParameter("@MarcaId", If(marcaId = 0, DBNull.Value, marcaId)),
                New SqlParameter("@Busqueda", If(String.IsNullOrEmpty(busqueda), DBNull.Value, busqueda))
            }
            Return ConexionDB.EjecutarSP_DataTable("sp_Articulos_Listar", parametros)
        End Function

        Public Shared Function Obtener(articuloId As Integer) As DataTable
            Dim parametros As SqlParameter() = {
                New SqlParameter("@ArticuloId", articuloId)
            }
            Return ConexionDB.EjecutarSP_DataTable("sp_Articulos_Obtener", parametros)
        End Function

        Public Shared Function Guardar(articuloId As Integer, codigo As String, descripcion As String,
                                       marcaId As Integer, subMarcaId As Integer, unidadMedida As String,
                                       precioVenta As Decimal, costoPromedio As Decimal, existencia As Decimal,
                                       stockMinimo As Decimal, stockMaximo As Decimal, tasaIVA As Decimal,
                                       tasaIEPS As Decimal, claveProdServSAT As String, claveUnidadSAT As String,
                                       estatus As String) As Integer

            Dim paramArticuloId As New SqlParameter("@ArticuloId", SqlDbType.Int)
            paramArticuloId.Direction = ParameterDirection.InputOutput
            If articuloId = 0 Then
                paramArticuloId.Value = DBNull.Value
            Else
                paramArticuloId.Value = articuloId
            End If

            Dim parametros As SqlParameter() = {
                paramArticuloId,
                New SqlParameter("@Codigo", codigo),
                New SqlParameter("@Descripcion", descripcion),
                New SqlParameter("@MarcaId", If(marcaId = 0, DBNull.Value, marcaId)),
                New SqlParameter("@SubMarcaId", If(subMarcaId = 0, DBNull.Value, subMarcaId)),
                New SqlParameter("@UnidadMedida", unidadMedida),
                New SqlParameter("@PrecioVenta", precioVenta),
                New SqlParameter("@CostoPromedio", costoPromedio),
                New SqlParameter("@Existencia", existencia),
                New SqlParameter("@StockMinimo", stockMinimo),
                New SqlParameter("@StockMaximo", stockMaximo),
                New SqlParameter("@TasaIVA", tasaIVA),
                New SqlParameter("@TasaIEPS", tasaIEPS),
                New SqlParameter("@ClaveProdServSAT", claveProdServSAT),
                New SqlParameter("@ClaveUnidadSAT", claveUnidadSAT),
                New SqlParameter("@Estatus", estatus)
            }

            ConexionDB.EjecutarSP_ConOutput("sp_Articulos_Guardar", parametros)
            Return Convert.ToInt32(paramArticuloId.Value)
        End Function

    End Class

    ' =====================================================================
    ' Capa de Acceso a Datos - Marcas y SubMarcas
    ' =====================================================================

    Public Class MarcasDAL

        Public Shared Function Listar(Optional estatus As String = Nothing) As DataTable
            Dim parametros As SqlParameter() = {
                New SqlParameter("@Estatus", If(String.IsNullOrEmpty(estatus), DBNull.Value, estatus))
            }
            Return ConexionDB.EjecutarSP_DataTable("sp_Marcas_Listar", parametros)
        End Function

        Public Shared Function Guardar(marcaId As Integer, nombre As String, descripcion As String, estatus As String) As Integer
            Dim paramMarcaId As New SqlParameter("@MarcaId", SqlDbType.Int)
            paramMarcaId.Direction = ParameterDirection.InputOutput
            If marcaId = 0 Then
                paramMarcaId.Value = DBNull.Value
            Else
                paramMarcaId.Value = marcaId
            End If

            Dim parametros As SqlParameter() = {
                paramMarcaId,
                New SqlParameter("@Nombre", nombre),
                New SqlParameter("@Descripcion", If(String.IsNullOrEmpty(descripcion), DBNull.Value, descripcion)),
                New SqlParameter("@Estatus", estatus)
            }

            ConexionDB.EjecutarSP_ConOutput("sp_Marcas_Guardar", parametros)
            Return Convert.ToInt32(paramMarcaId.Value)
        End Function

    End Class

    Public Class SubMarcasDAL

        Public Shared Function Listar(Optional marcaId As Integer = 0, Optional estatus As String = Nothing) As DataTable
            Dim parametros As SqlParameter() = {
                New SqlParameter("@MarcaId", If(marcaId = 0, DBNull.Value, marcaId)),
                New SqlParameter("@Estatus", If(String.IsNullOrEmpty(estatus), DBNull.Value, estatus))
            }
            Return ConexionDB.EjecutarSP_DataTable("sp_SubMarcas_Listar", parametros)
        End Function

        Public Shared Function Guardar(subMarcaId As Integer, marcaId As Integer, nombre As String, descripcion As String, estatus As String) As Integer
            Dim paramSubMarcaId As New SqlParameter("@SubMarcaId", SqlDbType.Int)
            paramSubMarcaId.Direction = ParameterDirection.InputOutput
            If subMarcaId = 0 Then
                paramSubMarcaId.Value = DBNull.Value
            Else
                paramSubMarcaId.Value = subMarcaId
            End If

            Dim parametros As SqlParameter() = {
                paramSubMarcaId,
                New SqlParameter("@MarcaId", marcaId),
                New SqlParameter("@Nombre", nombre),
                New SqlParameter("@Descripcion", If(String.IsNullOrEmpty(descripcion), DBNull.Value, descripcion)),
                New SqlParameter("@Estatus", estatus)
            }

            ConexionDB.EjecutarSP_ConOutput("sp_SubMarcas_Guardar", parametros)
            Return Convert.ToInt32(paramSubMarcaId.Value)
        End Function

    End Class

    ' =====================================================================
    ' Capa de Acceso a Datos - Proveedores
    ' =====================================================================

    Public Class ProveedoresDAL

        Public Shared Function Listar(Optional estatus As String = Nothing, Optional busqueda As String = Nothing) As DataTable
            Dim parametros As SqlParameter() = {
                New SqlParameter("@Estatus", If(String.IsNullOrEmpty(estatus), DBNull.Value, estatus)),
                New SqlParameter("@Busqueda", If(String.IsNullOrEmpty(busqueda), DBNull.Value, busqueda))
            }
            Return ConexionDB.EjecutarSP_DataTable("sp_Proveedores_Listar", parametros)
        End Function

        Public Shared Function Guardar(proveedorId As Integer, codigo As String, nombreComercial As String,
                                       razonSocial As String, rfc As String, calle As String,
                                       numeroExterior As String, numeroInterior As String, colonia As String,
                                       codigoPostal As String, localidad As String, municipio As String,
                                       estado As String, telefono As String, email As String, contacto As String,
                                       regimenFiscalSAT As String, diasCredito As Integer, estatus As String) As Integer

            Dim paramProveedorId As New SqlParameter("@ProveedorId", SqlDbType.Int)
            paramProveedorId.Direction = ParameterDirection.InputOutput
            If proveedorId = 0 Then
                paramProveedorId.Value = DBNull.Value
            Else
                paramProveedorId.Value = proveedorId
            End If

            Dim parametros As SqlParameter() = {
                paramProveedorId,
                New SqlParameter("@Codigo", codigo),
                New SqlParameter("@NombreComercial", nombreComercial),
                New SqlParameter("@RazonSocial", razonSocial),
                New SqlParameter("@RFC", rfc),
                New SqlParameter("@Calle", If(String.IsNullOrEmpty(calle), DBNull.Value, calle)),
                New SqlParameter("@NumeroExterior", If(String.IsNullOrEmpty(numeroExterior), DBNull.Value, numeroExterior)),
                New SqlParameter("@NumeroInterior", If(String.IsNullOrEmpty(numeroInterior), DBNull.Value, numeroInterior)),
                New SqlParameter("@Colonia", If(String.IsNullOrEmpty(colonia), DBNull.Value, colonia)),
                New SqlParameter("@CodigoPostal", If(String.IsNullOrEmpty(codigoPostal), DBNull.Value, codigoPostal)),
                New SqlParameter("@Localidad", If(String.IsNullOrEmpty(localidad), DBNull.Value, localidad)),
                New SqlParameter("@Municipio", If(String.IsNullOrEmpty(municipio), DBNull.Value, municipio)),
                New SqlParameter("@Estado", If(String.IsNullOrEmpty(estado), DBNull.Value, estado)),
                New SqlParameter("@Telefono", If(String.IsNullOrEmpty(telefono), DBNull.Value, telefono)),
                New SqlParameter("@Email", If(String.IsNullOrEmpty(email), DBNull.Value, email)),
                New SqlParameter("@Contacto", If(String.IsNullOrEmpty(contacto), DBNull.Value, contacto)),
                New SqlParameter("@RegimenFiscalSAT", If(String.IsNullOrEmpty(regimenFiscalSAT), DBNull.Value, regimenFiscalSAT)),
                New SqlParameter("@DiasCredito", diasCredito),
                New SqlParameter("@Estatus", estatus)
            }

            ConexionDB.EjecutarSP_ConOutput("sp_Proveedores_Guardar", parametros)
            Return Convert.ToInt32(paramProveedorId.Value)
        End Function

    End Class

End Namespace
