' =====================================================================
' Módulo de Cobranza - Code Behind
' =====================================================================

Imports System.Data
Imports BLL

Partial Class Cobranza_Cobranza
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not IsPostBack Then
            CargarCatalogos()
            txtFecha.Text = DateTime.Now.ToString("yyyy-MM-dd")
        End If
    End Sub

    Private Sub CargarCatalogos()
        ' Clientes
        Dim dtClientes As DataTable = CatalogosBLL.ObtenerClientes("A")
        ddlCliente.DataSource = dtClientes
        ddlCliente.DataTextField = "NombreComercial"
        ddlCliente.DataValueField = "ClienteId"
        ddlCliente.DataBind()
        ddlCliente.Items.Insert(0, New ListItem("-- Seleccione Cliente --", "0"))

        ' Forma de Pago
        Dim dtFormaPago As DataTable = CatalogosBLL.ObtenerFormaPago()
        ddlFormaPago.DataSource = dtFormaPago
        ddlFormaPago.DataTextField = "Descripcion"
        ddlFormaPago.DataValueField = "Clave"
        ddlFormaPago.DataBind()
    End Sub

    Protected Sub ddlCliente_SelectedIndexChanged(sender As Object, e As EventArgs) Handles ddlCliente.SelectedIndexChanged
        If ddlCliente.SelectedValue <> "0" Then
            CargarDocumentosPendientes()
        Else
            gvDocumentos.DataSource = Nothing
            gvDocumentos.DataBind()
        End If
    End Sub

    Private Sub CargarDocumentosPendientes()
        Dim dt As DataTable = CobranzaBLL.ObtenerDocumentosPendientes(Convert.ToInt32(ddlCliente.SelectedValue))
        gvDocumentos.DataSource = dt
        gvDocumentos.DataBind()
    End Sub

    Protected Sub btnRegistrar_Click(sender As Object, e As EventArgs) Handles btnRegistrar.Click
        Try
            ' Validaciones
            If ddlCliente.SelectedValue = "0" Then
                MostrarMensaje("Debe seleccionar un cliente", "warning")
                Return
            End If

            Dim importe As Decimal = Convert.ToDecimal(If(String.IsNullOrEmpty(txtImporte.Text), "0", txtImporte.Text))
            If importe <= 0 Then
                MostrarMensaje("El importe debe ser mayor a cero", "warning")
                Return
            End If

            ' Registrar pago
            Dim cobranzaId As Integer = CobranzaBLL.RegistrarPago(
                Convert.ToInt32(ddlCliente.SelectedValue),
                Convert.ToDateTime(txtFecha.Text),
                importe,
                ddlFormaPago.SelectedValue,
                "",
                txtReferencia.Text,
                "",
                ""
            )

            ' Aplicar a documentos seleccionados
            For Each row As GridViewRow In gvDocumentos.Rows
                Dim chk As CheckBox = CType(row.FindControl("chkSeleccionar"), CheckBox)
                If chk.Checked Then
                    Dim documentoId As Integer = Convert.ToInt32(gvDocumentos.DataKeys(row.RowIndex).Value)
                    Dim txtAplicar As TextBox = CType(row.FindControl("txtAplicar"), TextBox)
                    Dim importeAplicar As Decimal = Convert.ToDecimal(If(String.IsNullOrEmpty(txtAplicar.Text), "0", txtAplicar.Text))

                    If importeAplicar > 0 Then
                        CobranzaBLL.AplicarPagoADocumento(cobranzaId, documentoId, importeAplicar)
                    End If
                End If
            Next

            MostrarMensaje("Pago registrado correctamente", "success")
            CargarDocumentosPendientes()

            ' Limpiar
            txtImporte.Text = ""
            txtReferencia.Text = ""

        Catch ex As Exception
            MostrarMensaje("Error: " & ex.Message, "danger")
        End Try
    End Sub

    Private Sub MostrarMensaje(mensaje As String, tipo As String)
        pnlMensaje.CssClass = "alert alert-" & tipo & " alert-dismissible fade show"
        litMensaje.Text = mensaje
        pnlMensaje.Visible = True
    End Sub

End Class
