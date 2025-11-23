' =====================================================================
' Catálogo de Clientes - Code Behind
' =====================================================================

Imports System.Data
Imports BLL

Partial Class Catalogos_Clientes
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not IsPostBack Then
            CargarCatalogos()
            CargarClientes()
        End If
    End Sub

    ''' <summary>
    ''' Carga los catálogos SAT en los dropdowns
    ''' </summary>
    Private Sub CargarCatalogos()
        ' Régimen Fiscal
        Dim dtRegimen As DataTable = CatalogosBLL.ObtenerRegimenFiscal()
        ddlRegimenFiscal.DataSource = dtRegimen
        ddlRegimenFiscal.DataTextField = "Descripcion"
        ddlRegimenFiscal.DataValueField = "Clave"
        ddlRegimenFiscal.DataBind()
        ddlRegimenFiscal.Items.Insert(0, New ListItem("-- Seleccione --", ""))

        ' Uso CFDI
        Dim dtUsoCFDI As DataTable = CatalogosBLL.ObtenerUsoCFDI()
        ddlUsoCFDI.DataSource = dtUsoCFDI
        ddlUsoCFDI.DataTextField = "Descripcion"
        ddlUsoCFDI.DataValueField = "Clave"
        ddlUsoCFDI.DataBind()
        ddlUsoCFDI.Items.Insert(0, New ListItem("-- Seleccione --", ""))
    End Sub

    ''' <summary>
    ''' Carga la lista de clientes
    ''' </summary>
    Private Sub CargarClientes()
        Dim dt As DataTable = CatalogosBLL.ObtenerClientes(ddlEstatus.SelectedValue, txtBuscar.Text.Trim())
        gvClientes.DataSource = dt
        gvClientes.DataBind()
    End Sub

    ''' <summary>
    ''' Buscar clientes
    ''' </summary>
    Protected Sub btnBuscar_Click(sender As Object, e As EventArgs) Handles btnBuscar.Click
        CargarClientes()
    End Sub

    ''' <summary>
    ''' Filtrar por estatus
    ''' </summary>
    Protected Sub ddlEstatus_SelectedIndexChanged(sender As Object, e As EventArgs) Handles ddlEstatus.SelectedIndexChanged
        CargarClientes()
    End Sub

    ''' <summary>
    ''' Nuevo cliente
    ''' </summary>
    Protected Sub btnNuevo_Click(sender As Object, e As EventArgs) Handles btnNuevo.Click
        LimpiarFormulario()
        litTituloModal.Text = "Nuevo Cliente"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "mostrarModal", "mostrarModal();", True)
    End Sub

    ''' <summary>
    ''' Manejo de comandos del GridView
    ''' </summary>
    Protected Sub gvClientes_RowCommand(sender As Object, e As GridViewCommandEventArgs) Handles gvClientes.RowCommand
        Dim clienteId As Integer = Convert.ToInt32(e.CommandArgument)

        Select Case e.CommandName
            Case "Editar"
                CargarCliente(clienteId)
                litTituloModal.Text = "Editar Cliente"
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "mostrarModal", "mostrarModal();", True)

            Case "Eliminar"
                Try
                    ClientesDAL.Eliminar(clienteId)
                    MostrarMensaje("Cliente eliminado correctamente", "success")
                    CargarClientes()
                Catch ex As Exception
                    MostrarMensaje("Error al eliminar: " & ex.Message, "danger")
                End Try
        End Select
    End Sub

    ''' <summary>
    ''' Carga datos de un cliente para edición
    ''' </summary>
    Private Sub CargarCliente(clienteId As Integer)
        Dim dt As DataTable = CatalogosBLL.ObtenerCliente(clienteId)
        If dt.Rows.Count > 0 Then
            Dim row As DataRow = dt.Rows(0)

            hfClienteId.Value = clienteId.ToString()
            txtCodigo.Text = row("Codigo").ToString()
            txtNombreComercial.Text = row("NombreComercial").ToString()
            txtRazonSocial.Text = row("RazonSocial").ToString()
            txtRFC.Text = row("RFC").ToString()
            txtCodigoPostal.Text = row("CodigoPostal").ToString()
            txtCalle.Text = row("Calle").ToString()
            txtNumExterior.Text = row("NumeroExterior").ToString()
            txtNumInterior.Text = row("NumeroInterior").ToString()
            txtColonia.Text = row("Colonia").ToString()
            txtMunicipio.Text = row("Municipio").ToString()
            txtEstado.Text = row("Estado").ToString()
            txtTelefono.Text = row("Telefono").ToString()
            txtEmail.Text = row("Email").ToString()
            txtContacto.Text = row("Contacto").ToString()
            ddlRegimenFiscal.SelectedValue = row("RegimenFiscalSAT").ToString()
            ddlUsoCFDI.SelectedValue = row("UsoCFDI_Clave").ToString()
            txtLimiteCredito.Text = Convert.ToDecimal(row("LimiteCredito")).ToString("F2")
            txtDiasCredito.Text = row("DiasCredito").ToString()
            ddlEstatusCliente.SelectedValue = row("Estatus").ToString()
        End If
    End Sub

    ''' <summary>
    ''' Guardar cliente
    ''' </summary>
    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        If Not Page.IsValid Then Return

        Try
            Dim clienteId As Integer = Convert.ToInt32(hfClienteId.Value)

            clienteId = CatalogosBLL.GuardarCliente(
                clienteId,
                txtCodigo.Text.Trim(),
                txtNombreComercial.Text.Trim(),
                txtRazonSocial.Text.Trim(),
                txtRFC.Text.Trim().ToUpper(),
                txtCalle.Text.Trim(),
                txtNumExterior.Text.Trim(),
                txtNumInterior.Text.Trim(),
                txtColonia.Text.Trim(),
                txtCodigoPostal.Text.Trim(),
                "",
                txtMunicipio.Text.Trim(),
                txtEstado.Text.Trim(),
                txtTelefono.Text.Trim(),
                txtEmail.Text.Trim(),
                txtContacto.Text.Trim(),
                ddlRegimenFiscal.SelectedValue,
                ddlUsoCFDI.SelectedValue,
                Convert.ToDecimal(If(String.IsNullOrEmpty(txtLimiteCredito.Text), "0", txtLimiteCredito.Text)),
                Convert.ToInt32(If(String.IsNullOrEmpty(txtDiasCredito.Text), "0", txtDiasCredito.Text)),
                ddlEstatusCliente.SelectedValue
            )

            MostrarMensaje("Cliente guardado correctamente", "success")
            CargarClientes()
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "cerrarModal", "cerrarModal();", True)

        Catch ex As Exception
            MostrarMensaje("Error: " & ex.Message, "danger")
        End Try
    End Sub

    ''' <summary>
    ''' Paginación del GridView
    ''' </summary>
    Protected Sub gvClientes_PageIndexChanging(sender As Object, e As GridViewPageEventArgs) Handles gvClientes.PageIndexChanging
        gvClientes.PageIndex = e.NewPageIndex
        CargarClientes()
    End Sub

    ''' <summary>
    ''' Limpia el formulario
    ''' </summary>
    Private Sub LimpiarFormulario()
        hfClienteId.Value = "0"
        txtCodigo.Text = ""
        txtNombreComercial.Text = ""
        txtRazonSocial.Text = ""
        txtRFC.Text = ""
        txtCodigoPostal.Text = ""
        txtCalle.Text = ""
        txtNumExterior.Text = ""
        txtNumInterior.Text = ""
        txtColonia.Text = ""
        txtMunicipio.Text = ""
        txtEstado.Text = ""
        txtTelefono.Text = ""
        txtEmail.Text = ""
        txtContacto.Text = ""
        ddlRegimenFiscal.SelectedIndex = 0
        ddlUsoCFDI.SelectedIndex = 0
        txtLimiteCredito.Text = "0"
        txtDiasCredito.Text = "0"
        ddlEstatusCliente.SelectedValue = "A"
    End Sub

    ''' <summary>
    ''' Muestra mensaje al usuario
    ''' </summary>
    Private Sub MostrarMensaje(mensaje As String, tipo As String)
        pnlMensaje.CssClass = "alert alert-" & tipo & " alert-dismissible fade show"
        litMensaje.Text = mensaje
        pnlMensaje.Visible = True
    End Sub

End Class
