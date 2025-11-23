' =====================================================================
' Página de Inicio
' =====================================================================

Imports System.Data
Imports BLL

Partial Class _Default
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not IsPostBack Then
            CargarDatosEmpresa()
            CargarDocumentosRecientes()
        End If
    End Sub

    Private Sub CargarDatosEmpresa()
        Dim dt As DataTable = CatalogosBLL.ObtenerEmpresa()
        If dt.Rows.Count > 0 Then
            lblEmpresa.Text = dt.Rows(0)("RazonSocial").ToString()
            lblRFC.Text = dt.Rows(0)("RFC").ToString()
        Else
            lblEmpresa.Text = "(No configurada)"
            lblRFC.Text = "(No configurado)"
        End If
    End Sub

    Private Sub CargarDocumentosRecientes()
        Dim dt As DataTable = VentasBLL.ObtenerDocumentos()
        ' Tomar solo los últimos 10
        If dt.Rows.Count > 10 Then
            Dim dtRecientes As DataTable = dt.Clone()
            For i As Integer = 0 To 9
                dtRecientes.ImportRow(dt.Rows(i))
            Next
            gvRecientes.DataSource = dtRecientes
        Else
            gvRecientes.DataSource = dt
        End If
        gvRecientes.DataBind()
    End Sub

End Class
