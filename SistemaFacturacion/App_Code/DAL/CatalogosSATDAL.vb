' =====================================================================
' Capa de Acceso a Datos - Catálogos SAT
' =====================================================================

Imports System.Data
Imports System.Data.SqlClient

Namespace DAL

    Public Class CatalogosSATDAL

        ''' <summary>
        ''' Obtiene el catálogo de Régimen Fiscal
        ''' </summary>
        Public Shared Function ObtenerRegimenFiscal(Optional soloActivos As Boolean = True) As DataTable
            Dim sql As String = "SELECT Clave, Descripcion, Fisica, Moral FROM Sat_RegimenFiscal"
            If soloActivos Then sql &= " WHERE Activo = 1"
            sql &= " ORDER BY Clave"

            Using conn As SqlConnection = ConexionDB.ObtenerConexion()
                Using cmd As New SqlCommand(sql, conn)
                    Using da As New SqlDataAdapter(cmd)
                        Dim dt As New DataTable()
                        da.Fill(dt)
                        Return dt
                    End Using
                End Using
            End Using
        End Function

        ''' <summary>
        ''' Obtiene el catálogo de Uso de CFDI
        ''' </summary>
        Public Shared Function ObtenerUsoCFDI(Optional soloActivos As Boolean = True) As DataTable
            Dim sql As String = "SELECT Clave, Descripcion, Fisica, Moral FROM Sat_UsoCFDI"
            If soloActivos Then sql &= " WHERE Activo = 1"
            sql &= " ORDER BY Clave"

            Using conn As SqlConnection = ConexionDB.ObtenerConexion()
                Using cmd As New SqlCommand(sql, conn)
                    Using da As New SqlDataAdapter(cmd)
                        Dim dt As New DataTable()
                        da.Fill(dt)
                        Return dt
                    End Using
                End Using
            End Using
        End Function

        ''' <summary>
        ''' Obtiene el catálogo de Forma de Pago
        ''' </summary>
        Public Shared Function ObtenerFormaPago(Optional soloActivos As Boolean = True) As DataTable
            Dim sql As String = "SELECT Clave, Descripcion FROM Sat_FormaPago"
            If soloActivos Then sql &= " WHERE Activo = 1"
            sql &= " ORDER BY Clave"

            Using conn As SqlConnection = ConexionDB.ObtenerConexion()
                Using cmd As New SqlCommand(sql, conn)
                    Using da As New SqlDataAdapter(cmd)
                        Dim dt As New DataTable()
                        da.Fill(dt)
                        Return dt
                    End Using
                End Using
            End Using
        End Function

        ''' <summary>
        ''' Obtiene el catálogo de Método de Pago
        ''' </summary>
        Public Shared Function ObtenerMetodoPago(Optional soloActivos As Boolean = True) As DataTable
            Dim sql As String = "SELECT Clave, Descripcion FROM Sat_MetodoPago"
            If soloActivos Then sql &= " WHERE Activo = 1"
            sql &= " ORDER BY Clave"

            Using conn As SqlConnection = ConexionDB.ObtenerConexion()
                Using cmd As New SqlCommand(sql, conn)
                    Using da As New SqlDataAdapter(cmd)
                        Dim dt As New DataTable()
                        da.Fill(dt)
                        Return dt
                    End Using
                End Using
            End Using
        End Function

        ''' <summary>
        ''' Obtiene el catálogo de Moneda
        ''' </summary>
        Public Shared Function ObtenerMoneda(Optional soloActivos As Boolean = True) As DataTable
            Dim sql As String = "SELECT Clave, Descripcion, Decimales FROM Sat_Moneda"
            If soloActivos Then sql &= " WHERE Activo = 1"
            sql &= " ORDER BY Clave"

            Using conn As SqlConnection = ConexionDB.ObtenerConexion()
                Using cmd As New SqlCommand(sql, conn)
                    Using da As New SqlDataAdapter(cmd)
                        Dim dt As New DataTable()
                        da.Fill(dt)
                        Return dt
                    End Using
                End Using
            End Using
        End Function

        ''' <summary>
        ''' Obtiene el catálogo de Clave Producto/Servicio SAT
        ''' </summary>
        Public Shared Function ObtenerClaveProdServ(Optional busqueda As String = Nothing) As DataTable
            Dim sql As String = "SELECT TOP 100 Clave, Descripcion FROM Sat_ClaveProdServ WHERE Activo = 1"
            If Not String.IsNullOrEmpty(busqueda) Then
                sql &= " AND (Clave LIKE @Busqueda OR Descripcion LIKE @Busqueda)"
            End If
            sql &= " ORDER BY Clave"

            Using conn As SqlConnection = ConexionDB.ObtenerConexion()
                Using cmd As New SqlCommand(sql, conn)
                    If Not String.IsNullOrEmpty(busqueda) Then
                        cmd.Parameters.AddWithValue("@Busqueda", "%" & busqueda & "%")
                    End If
                    Using da As New SqlDataAdapter(cmd)
                        Dim dt As New DataTable()
                        da.Fill(dt)
                        Return dt
                    End Using
                End Using
            End Using
        End Function

        ''' <summary>
        ''' Obtiene el catálogo de Clave Unidad SAT
        ''' </summary>
        Public Shared Function ObtenerClaveUnidad(Optional busqueda As String = Nothing) As DataTable
            Dim sql As String = "SELECT Clave, Nombre, Descripcion FROM Sat_ClaveUnidad WHERE Activo = 1"
            If Not String.IsNullOrEmpty(busqueda) Then
                sql &= " AND (Clave LIKE @Busqueda OR Nombre LIKE @Busqueda)"
            End If
            sql &= " ORDER BY Clave"

            Using conn As SqlConnection = ConexionDB.ObtenerConexion()
                Using cmd As New SqlCommand(sql, conn)
                    If Not String.IsNullOrEmpty(busqueda) Then
                        cmd.Parameters.AddWithValue("@Busqueda", "%" & busqueda & "%")
                    End If
                    Using da As New SqlDataAdapter(cmd)
                        Dim dt As New DataTable()
                        da.Fill(dt)
                        Return dt
                    End Using
                End Using
            End Using
        End Function

        ''' <summary>
        ''' Obtiene datos de la empresa (emisor)
        ''' </summary>
        Public Shared Function ObtenerEmpresa(Optional empresaId As Integer = 0) As DataTable
            Dim parametros As SqlParameter() = {
                New SqlParameter("@EmpresaId", If(empresaId = 0, DBNull.Value, empresaId))
            }
            Return ConexionDB.EjecutarSP_DataTable("sp_Empresa_Obtener", parametros)
        End Function

    End Class

End Namespace
