' =====================================================================
' Clase Base de Conexión a Base de Datos
' Sistema de Facturación CFDI 4.0
' =====================================================================

Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration

Namespace DAL

    ''' <summary>
    ''' Clase base para todas las operaciones de acceso a datos
    ''' Proporciona métodos comunes de conexión y ejecución
    ''' </summary>
    Public Class ConexionDB

        Private Shared _connectionString As String = ConfigurationManager.ConnectionStrings("VENTAS").ConnectionString

        ''' <summary>
        ''' Obtiene una nueva conexión a la base de datos
        ''' </summary>
        Public Shared Function ObtenerConexion() As SqlConnection
            Return New SqlConnection(_connectionString)
        End Function

        ''' <summary>
        ''' Ejecuta un stored procedure que retorna un DataTable
        ''' </summary>
        Public Shared Function EjecutarSP_DataTable(spNombre As String, Optional parametros As SqlParameter() = Nothing) As DataTable
            Dim dt As New DataTable()
            Try
                Using conn As SqlConnection = ObtenerConexion()
                    Using cmd As New SqlCommand(spNombre, conn)
                        cmd.CommandType = CommandType.StoredProcedure
                        cmd.CommandTimeout = 60

                        If parametros IsNot Nothing Then
                            cmd.Parameters.AddRange(parametros)
                        End If

                        Using da As New SqlDataAdapter(cmd)
                            da.Fill(dt)
                        End Using
                    End Using
                End Using
            Catch ex As Exception
                RegistrarError("ConexionDB", "EjecutarSP_DataTable", ex.Message, spNombre)
                Throw
            End Try
            Return dt
        End Function

        ''' <summary>
        ''' Ejecuta un stored procedure que retorna un DataSet (múltiples tablas)
        ''' </summary>
        Public Shared Function EjecutarSP_DataSet(spNombre As String, Optional parametros As SqlParameter() = Nothing) As DataSet
            Dim ds As New DataSet()
            Try
                Using conn As SqlConnection = ObtenerConexion()
                    Using cmd As New SqlCommand(spNombre, conn)
                        cmd.CommandType = CommandType.StoredProcedure
                        cmd.CommandTimeout = 60

                        If parametros IsNot Nothing Then
                            cmd.Parameters.AddRange(parametros)
                        End If

                        Using da As New SqlDataAdapter(cmd)
                            da.Fill(ds)
                        End Using
                    End Using
                End Using
            Catch ex As Exception
                RegistrarError("ConexionDB", "EjecutarSP_DataSet", ex.Message, spNombre)
                Throw
            End Try
            Return ds
        End Function

        ''' <summary>
        ''' Ejecuta un stored procedure que no retorna datos (INSERT, UPDATE, DELETE)
        ''' </summary>
        Public Shared Function EjecutarSP_NonQuery(spNombre As String, Optional parametros As SqlParameter() = Nothing) As Integer
            Dim resultado As Integer = 0
            Try
                Using conn As SqlConnection = ObtenerConexion()
                    conn.Open()
                    Using cmd As New SqlCommand(spNombre, conn)
                        cmd.CommandType = CommandType.StoredProcedure
                        cmd.CommandTimeout = 60

                        If parametros IsNot Nothing Then
                            cmd.Parameters.AddRange(parametros)
                        End If

                        resultado = cmd.ExecuteNonQuery()
                    End Using
                End Using
            Catch ex As Exception
                RegistrarError("ConexionDB", "EjecutarSP_NonQuery", ex.Message, spNombre)
                Throw
            End Try
            Return resultado
        End Function

        ''' <summary>
        ''' Ejecuta un stored procedure que retorna un valor escalar
        ''' </summary>
        Public Shared Function EjecutarSP_Escalar(spNombre As String, Optional parametros As SqlParameter() = Nothing) As Object
            Dim resultado As Object = Nothing
            Try
                Using conn As SqlConnection = ObtenerConexion()
                    conn.Open()
                    Using cmd As New SqlCommand(spNombre, conn)
                        cmd.CommandType = CommandType.StoredProcedure
                        cmd.CommandTimeout = 60

                        If parametros IsNot Nothing Then
                            cmd.Parameters.AddRange(parametros)
                        End If

                        resultado = cmd.ExecuteScalar()
                    End Using
                End Using
            Catch ex As Exception
                RegistrarError("ConexionDB", "EjecutarSP_Escalar", ex.Message, spNombre)
                Throw
            End Try
            Return resultado
        End Function

        ''' <summary>
        ''' Ejecuta un stored procedure con parámetros de salida
        ''' </summary>
        Public Shared Function EjecutarSP_ConOutput(spNombre As String, parametros As SqlParameter()) As SqlParameter()
            Try
                Using conn As SqlConnection = ObtenerConexion()
                    conn.Open()
                    Using cmd As New SqlCommand(spNombre, conn)
                        cmd.CommandType = CommandType.StoredProcedure
                        cmd.CommandTimeout = 60

                        If parametros IsNot Nothing Then
                            cmd.Parameters.AddRange(parametros)
                        End If

                        cmd.ExecuteNonQuery()
                    End Using
                End Using
            Catch ex As Exception
                RegistrarError("ConexionDB", "EjecutarSP_ConOutput", ex.Message, spNombre)
                Throw
            End Try
            Return parametros
        End Function

        ''' <summary>
        ''' Registra errores en la base de datos
        ''' </summary>
        Private Shared Sub RegistrarError(modulo As String, procedimiento As String, mensaje As String, Optional datos As String = "")
            Try
                Dim parametros As SqlParameter() = {
                    New SqlParameter("@Modulo", modulo),
                    New SqlParameter("@Procedimiento", procedimiento),
                    New SqlParameter("@MensajeError", mensaje),
                    New SqlParameter("@DatosAdicionales", datos)
                }

                Using conn As SqlConnection = ObtenerConexion()
                    conn.Open()
                    Using cmd As New SqlCommand("sp_RegistrarError", conn)
                        cmd.CommandType = CommandType.StoredProcedure
                        cmd.Parameters.AddRange(parametros)
                        cmd.ExecuteNonQuery()
                    End Using
                End Using
            Catch
                ' Si falla el registro, no hacer nada
            End Try
        End Sub

        ''' <summary>
        ''' Convierte DBNull a Nothing/valor predeterminado
        ''' </summary>
        Public Shared Function ConvertirDBNull(Of T)(valor As Object, Optional valorPredeterminado As T = Nothing) As T
            If valor Is DBNull.Value OrElse valor Is Nothing Then
                Return valorPredeterminado
            End If
            Return CType(valor, T)
        End Function

    End Class

End Namespace
