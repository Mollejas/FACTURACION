' =====================================================================
' Capa de Acceso a Datos - Clientes
' =====================================================================

Imports System.Data
Imports System.Data.SqlClient

Namespace DAL

    Public Class ClientesDAL

        ''' <summary>
        ''' Obtiene lista de clientes con filtros opcionales
        ''' </summary>
        Public Shared Function Listar(Optional estatus As String = Nothing, Optional busqueda As String = Nothing) As DataTable
            Dim parametros As SqlParameter() = {
                New SqlParameter("@Estatus", If(String.IsNullOrEmpty(estatus), DBNull.Value, estatus)),
                New SqlParameter("@Busqueda", If(String.IsNullOrEmpty(busqueda), DBNull.Value, busqueda))
            }
            Return ConexionDB.EjecutarSP_DataTable("sp_Clientes_Listar", parametros)
        End Function

        ''' <summary>
        ''' Obtiene un cliente por su ID
        ''' </summary>
        Public Shared Function Obtener(clienteId As Integer) As DataTable
            Dim parametros As SqlParameter() = {
                New SqlParameter("@ClienteId", clienteId)
            }
            Return ConexionDB.EjecutarSP_DataTable("sp_Clientes_Obtener", parametros)
        End Function

        ''' <summary>
        ''' Guarda (inserta o actualiza) un cliente
        ''' </summary>
        Public Shared Function Guardar(clienteId As Integer, codigo As String, nombreComercial As String,
                                       razonSocial As String, rfc As String, calle As String,
                                       numeroExterior As String, numeroInterior As String, colonia As String,
                                       codigoPostal As String, localidad As String, municipio As String,
                                       estado As String, telefono As String, email As String, contacto As String,
                                       regimenFiscalSAT As String, usoCFDI_Clave As String,
                                       limiteCredito As Decimal, diasCredito As Integer, estatus As String) As Integer

            Dim paramClienteId As New SqlParameter("@ClienteId", SqlDbType.Int)
            paramClienteId.Direction = ParameterDirection.InputOutput
            If clienteId = 0 Then
                paramClienteId.Value = DBNull.Value
            Else
                paramClienteId.Value = clienteId
            End If

            Dim parametros As SqlParameter() = {
                paramClienteId,
                New SqlParameter("@Codigo", codigo),
                New SqlParameter("@NombreComercial", nombreComercial),
                New SqlParameter("@RazonSocial", razonSocial),
                New SqlParameter("@RFC", rfc),
                New SqlParameter("@Calle", If(String.IsNullOrEmpty(calle), DBNull.Value, calle)),
                New SqlParameter("@NumeroExterior", If(String.IsNullOrEmpty(numeroExterior), DBNull.Value, numeroExterior)),
                New SqlParameter("@NumeroInterior", If(String.IsNullOrEmpty(numeroInterior), DBNull.Value, numeroInterior)),
                New SqlParameter("@Colonia", If(String.IsNullOrEmpty(colonia), DBNull.Value, colonia)),
                New SqlParameter("@CodigoPostal", codigoPostal),
                New SqlParameter("@Localidad", If(String.IsNullOrEmpty(localidad), DBNull.Value, localidad)),
                New SqlParameter("@Municipio", If(String.IsNullOrEmpty(municipio), DBNull.Value, municipio)),
                New SqlParameter("@Estado", If(String.IsNullOrEmpty(estado), DBNull.Value, estado)),
                New SqlParameter("@Telefono", If(String.IsNullOrEmpty(telefono), DBNull.Value, telefono)),
                New SqlParameter("@Email", If(String.IsNullOrEmpty(email), DBNull.Value, email)),
                New SqlParameter("@Contacto", If(String.IsNullOrEmpty(contacto), DBNull.Value, contacto)),
                New SqlParameter("@RegimenFiscalSAT", regimenFiscalSAT),
                New SqlParameter("@UsoCFDI_Clave", usoCFDI_Clave),
                New SqlParameter("@LimiteCredito", limiteCredito),
                New SqlParameter("@DiasCredito", diasCredito),
                New SqlParameter("@Estatus", estatus)
            }

            ConexionDB.EjecutarSP_ConOutput("sp_Clientes_Guardar", parametros)
            Return Convert.ToInt32(paramClienteId.Value)
        End Function

        ''' <summary>
        ''' Elimina (cambia estatus) un cliente
        ''' </summary>
        Public Shared Function Eliminar(clienteId As Integer) As Boolean
            Try
                Dim dt As DataTable = Obtener(clienteId)
                If dt.Rows.Count > 0 Then
                    Dim row As DataRow = dt.Rows(0)
                    Guardar(clienteId, row("Codigo").ToString(), row("NombreComercial").ToString(),
                           row("RazonSocial").ToString(), row("RFC").ToString(), row("Calle").ToString(),
                           row("NumeroExterior").ToString(), row("NumeroInterior").ToString(),
                           row("Colonia").ToString(), row("CodigoPostal").ToString(),
                           row("Localidad").ToString(), row("Municipio").ToString(),
                           row("Estado").ToString(), row("Telefono").ToString(),
                           row("Email").ToString(), row("Contacto").ToString(),
                           row("RegimenFiscalSAT").ToString(), row("UsoCFDI_Clave").ToString(),
                           Convert.ToDecimal(row("LimiteCredito")), Convert.ToInt32(row("DiasCredito")), "I")
                    Return True
                End If
            Catch ex As Exception
                Throw
            End Try
            Return False
        End Function

    End Class

End Namespace
