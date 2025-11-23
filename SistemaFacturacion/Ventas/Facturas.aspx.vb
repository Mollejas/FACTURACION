' =====================================================================
' Lista de Facturas - Code Behind
' =====================================================================

Imports System.Data
Imports BLL

Partial Class Ventas_Facturas
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not IsPostBack Then
            CargarCatalogos()
            ' Establecer fechas por defecto (mes actual)
            txtFechaInicio.Text = New DateTime(DateTime.Now.Year, DateTime.Now.Month, 1).ToString("yyyy-MM-dd")
            txtFechaFin.Text = DateTime.Now.ToString("yyyy-MM-dd")
            CargarFacturas()
        End If
    End Sub

    Private Sub CargarCatalogos()
        Dim dtClientes As DataTable = CatalogosBLL.ObtenerClientes("A")
        ddlCliente.DataSource = dtClientes
        ddlCliente.DataTextField = "NombreComercial"
        ddlCliente.DataValueField = "ClienteId"
        ddlCliente.DataBind()
        ddlCliente.Items.Insert(0, New ListItem("-- Todos --", "0"))
    End Sub

    Private Sub CargarFacturas()
        Dim fechaInicio As DateTime = DateTime.MinValue
        Dim fechaFin As DateTime = DateTime.MinValue
        Dim clienteId As Integer = Convert.ToInt32(ddlCliente.SelectedValue)

        If Not String.IsNullOrEmpty(txtFechaInicio.Text) Then
            fechaInicio = Convert.ToDateTime(txtFechaInicio.Text)
        End If

        If Not String.IsNullOrEmpty(txtFechaFin.Text) Then
            fechaFin = Convert.ToDateTime(txtFechaFin.Text).AddDays(1).AddSeconds(-1)
        End If

        Dim dt As DataTable = VentasBLL.ObtenerDocumentos("FAC", clienteId, ddlEstatus.SelectedValue, fechaInicio, fechaFin)
        gvFacturas.DataSource = dt
        gvFacturas.DataBind()
    End Sub

    Protected Sub btnBuscar_Click(sender As Object, e As EventArgs) Handles btnBuscar.Click
        CargarFacturas()
    End Sub

    Protected Sub gvFacturas_PageIndexChanging(sender As Object, e As GridViewPageEventArgs) Handles gvFacturas.PageIndexChanging
        gvFacturas.PageIndex = e.NewPageIndex
        CargarFacturas()
    End Sub

    Protected Function GetEstatusTexto(estatus As String) As String
        Select Case estatus
            Case "B" : Return "<span class='badge bg-secondary'>Borrador</span>"
            Case "E" : Return "<span class='badge bg-primary'>Emitido</span>"
            Case "P" : Return "<span class='badge bg-success'>Pagado</span>"
            Case "A" : Return "<span class='badge bg-warning'>Parcial</span>"
            Case "C" : Return "<span class='badge bg-danger'>Cancelado</span>"
            Case Else : Return estatus
        End Select
    End Function

End Class
