' =====================================================================
' Documento de Venta - Code Behind
' Maneja: Cotizaciones, Pedidos, Remisiones y Facturas
' =====================================================================

Imports System.Data
Imports System.Configuration
Imports BLL
Imports DAL

Partial Class Ventas_NuevoDocumento
    Inherits System.Web.UI.Page

    Private _empresaId As Integer = Convert.ToInt32(ConfigurationManager.AppSettings("EmpresaId"))

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not IsPostBack Then
            CargarCatalogos()

            ' Verificar si se está editando un documento existente
            Dim documentoId As String = Request.QueryString("id")
            Dim tipo As String = Request.QueryString("tipo")

            If Not String.IsNullOrEmpty(documentoId) Then
                CargarDocumento(Convert.ToInt32(documentoId))
            ElseIf Not String.IsNullOrEmpty(tipo) Then
                ddlTipoDocumento.SelectedValue = tipo
                ActualizarSerie()
            Else
                txtFecha.Text = DateTime.Now.ToString("yyyy-MM-dd")
                ActualizarSerie()
            End If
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

        ' Artículos
        Dim dtArticulos As DataTable = CatalogosBLL.ObtenerArticulos("A")
        ddlArticulo.DataSource = dtArticulos
        ddlArticulo.DataTextField = "Descripcion"
        ddlArticulo.DataValueField = "ArticuloId"
        ddlArticulo.DataBind()
        ddlArticulo.Items.Insert(0, New ListItem("-- Seleccione Artículo --", "0"))

        ' Moneda
        Dim dtMoneda As DataTable = CatalogosBLL.ObtenerMoneda()
        ddlMoneda.DataSource = dtMoneda
        ddlMoneda.DataTextField = "Descripcion"
        ddlMoneda.DataValueField = "Clave"
        ddlMoneda.DataBind()

        ' Forma de Pago
        Dim dtFormaPago As DataTable = CatalogosBLL.ObtenerFormaPago()
        ddlFormaPago.DataSource = dtFormaPago
        ddlFormaPago.DataTextField = "Descripcion"
        ddlFormaPago.DataValueField = "Clave"
        ddlFormaPago.DataBind()

        ' Método de Pago
        Dim dtMetodoPago As DataTable = CatalogosBLL.ObtenerMetodoPago()
        ddlMetodoPago.DataSource = dtMetodoPago
        ddlMetodoPago.DataTextField = "Descripcion"
        ddlMetodoPago.DataValueField = "Clave"
        ddlMetodoPago.DataBind()
    End Sub

    Private Sub ActualizarSerie()
        Select Case ddlTipoDocumento.SelectedValue
            Case "COT"
                txtSerie.Text = ConfigurationManager.AppSettings("SerieCotizacion")
                litTitulo.Text = "Nueva Cotización"
            Case "PED"
                txtSerie.Text = ConfigurationManager.AppSettings("SeriePedido")
                litTitulo.Text = "Nuevo Pedido"
            Case "REM"
                txtSerie.Text = ConfigurationManager.AppSettings("SerieRemision")
                litTitulo.Text = "Nueva Remisión"
            Case "FAC"
                txtSerie.Text = ConfigurationManager.AppSettings("SerieFactura")
                litTitulo.Text = "Nueva Factura"
        End Select
    End Sub

    Protected Sub ddlTipoDocumento_SelectedIndexChanged(sender As Object, e As EventArgs) Handles ddlTipoDocumento.SelectedIndexChanged
        ActualizarSerie()
    End Sub

    Protected Sub ddlCliente_SelectedIndexChanged(sender As Object, e As EventArgs) Handles ddlCliente.SelectedIndexChanged
        If ddlCliente.SelectedValue <> "0" Then
            Dim dt As DataTable = CatalogosBLL.ObtenerCliente(Convert.ToInt32(ddlCliente.SelectedValue))
            If dt.Rows.Count > 0 Then
                txtClienteRFC.Text = dt.Rows(0)("RFC").ToString()
                txtClienteRegimen.Text = dt.Rows(0)("RegimenFiscalDesc").ToString()
            End If
        Else
            txtClienteRFC.Text = ""
            txtClienteRegimen.Text = ""
        End If
    End Sub

    Protected Sub ddlArticulo_SelectedIndexChanged(sender As Object, e As EventArgs) Handles ddlArticulo.SelectedIndexChanged
        If ddlArticulo.SelectedValue <> "0" Then
            Dim dt As DataTable = CatalogosBLL.ObtenerArticulo(Convert.ToInt32(ddlArticulo.SelectedValue))
            If dt.Rows.Count > 0 Then
                txtPrecioUnitario.Text = Convert.ToDecimal(dt.Rows(0)("PrecioVenta")).ToString("F2")
            End If
        Else
            txtPrecioUnitario.Text = ""
        End If
    End Sub

    Protected Sub btnAgregarArticulo_Click(sender As Object, e As EventArgs) Handles btnAgregarArticulo.Click
        Try
            ' Validaciones
            If ddlArticulo.SelectedValue = "0" Then
                MostrarMensaje("Debe seleccionar un artículo", "warning")
                Return
            End If

            Dim cantidad As Decimal = Convert.ToDecimal(If(String.IsNullOrEmpty(txtCantidad.Text), "1", txtCantidad.Text))
            Dim precioUnitario As Decimal = Convert.ToDecimal(If(String.IsNullOrEmpty(txtPrecioUnitario.Text), "0", txtPrecioUnitario.Text))
            Dim descuento As Decimal = Convert.ToDecimal(If(String.IsNullOrEmpty(txtDescuento.Text), "0", txtDescuento.Text))

            If cantidad <= 0 Then
                MostrarMensaje("La cantidad debe ser mayor a cero", "warning")
                Return
            End If

            ' Crear documento si no existe
            Dim documentoId As Integer = Convert.ToInt32(hfDocumentoId.Value)
            If documentoId = 0 Then
                If ddlCliente.SelectedValue = "0" Then
                    MostrarMensaje("Debe seleccionar un cliente primero", "warning")
                    Return
                End If

                documentoId = VentasBLL.CrearDocumento(
                    ddlTipoDocumento.SelectedValue,
                    Convert.ToInt32(ddlCliente.SelectedValue),
                    Convert.ToDateTime(txtFecha.Text),
                    ddlMoneda.SelectedValue,
                    Convert.ToDecimal(txtTipoCambio.Text),
                    ddlFormaPago.SelectedValue,
                    ddlMetodoPago.SelectedValue,
                    txtCondicionesPago.Text,
                    txtObservaciones.Text
                )

                hfDocumentoId.Value = documentoId.ToString()
            End If

            ' Agregar línea
            VentasBLL.AgregarDetalle(documentoId, Convert.ToInt32(ddlArticulo.SelectedValue),
                                    cantidad, precioUnitario, descuento, 0)

            ' Recargar documento
            CargarDocumento(documentoId)

            ' Limpiar campos
            ddlArticulo.SelectedIndex = 0
            txtCantidad.Text = "1"
            txtPrecioUnitario.Text = ""
            txtDescuento.Text = "0"

            MostrarMensaje("Artículo agregado correctamente", "success")

        Catch ex As Exception
            MostrarMensaje("Error al agregar artículo: " & ex.Message, "danger")
        End Try
    End Sub

    Protected Sub gvDetalle_RowCommand(sender As Object, e As GridViewCommandEventArgs) Handles gvDetalle.RowCommand
        If e.CommandName = "EliminarLinea" Then
            Try
                Dim detalleId As Integer = Convert.ToInt32(e.CommandArgument)
                Dim documentoId As Integer = Convert.ToInt32(hfDocumentoId.Value)

                VentasBLL.EliminarDetalle(detalleId, documentoId)
                CargarDocumento(documentoId)
                MostrarMensaje("Línea eliminada", "success")

            Catch ex As Exception
                MostrarMensaje("Error: " & ex.Message, "danger")
            End Try
        End If
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Try
            Dim documentoId As Integer = Convert.ToInt32(hfDocumentoId.Value)

            If documentoId = 0 Then
                ' Crear nuevo documento
                If ddlCliente.SelectedValue = "0" Then
                    MostrarMensaje("Debe seleccionar un cliente", "warning")
                    Return
                End If

                documentoId = VentasBLL.CrearDocumento(
                    ddlTipoDocumento.SelectedValue,
                    Convert.ToInt32(ddlCliente.SelectedValue),
                    Convert.ToDateTime(txtFecha.Text),
                    ddlMoneda.SelectedValue,
                    Convert.ToDecimal(txtTipoCambio.Text),
                    ddlFormaPago.SelectedValue,
                    ddlMetodoPago.SelectedValue,
                    txtCondicionesPago.Text,
                    txtObservaciones.Text
                )

                hfDocumentoId.Value = documentoId.ToString()
            Else
                ' Actualizar documento existente
                VentasBLL.ActualizarDocumento(
                    documentoId,
                    Convert.ToInt32(ddlCliente.SelectedValue),
                    Convert.ToDateTime(txtFecha.Text),
                    DateTime.MinValue,
                    ddlMoneda.SelectedValue,
                    Convert.ToDecimal(txtTipoCambio.Text),
                    ddlFormaPago.SelectedValue,
                    ddlMetodoPago.SelectedValue,
                    txtCondicionesPago.Text,
                    txtObservaciones.Text,
                    ""
                )
            End If

            CargarDocumento(documentoId)
            MostrarMensaje("Documento guardado correctamente", "success")

        Catch ex As Exception
            MostrarMensaje("Error: " & ex.Message, "danger")
        End Try
    End Sub

    Protected Sub btnEmitir_Click(sender As Object, e As EventArgs) Handles btnEmitir.Click
        Try
            Dim documentoId As Integer = Convert.ToInt32(hfDocumentoId.Value)
            If documentoId = 0 Then
                MostrarMensaje("Debe guardar el documento primero", "warning")
                Return
            End If

            VentasBLL.EmitirDocumento(documentoId)
            CargarDocumento(documentoId)
            MostrarMensaje("Documento emitido correctamente", "success")

        Catch ex As Exception
            MostrarMensaje("Error: " & ex.Message, "danger")
        End Try
    End Sub

    Protected Sub btnGenerarCFDI_Click(sender As Object, e As EventArgs) Handles btnGenerarCFDI.Click
        Try
            Dim documentoId As Integer = Convert.ToInt32(hfDocumentoId.Value)

            ' Crear registro CFDI
            Dim cfdiId As Integer = CFDIDAL.Crear(documentoId)

            ' Generar XML
            Dim xml As String = GeneradorCFDI.GenerarXML(documentoId)

            ' Aquí se enviaría al PAC para timbrado
            ' GeneradorCFDI.TimbrarCFDI(cfdiId, xml)

            MostrarMensaje("CFDI generado correctamente. XML guardado en base de datos.", "success")

        Catch ex As Exception
            MostrarMensaje("Error al generar CFDI: " & ex.Message, "danger")
        End Try
    End Sub

    Protected Sub btnConvertir_Click(sender As Object, e As EventArgs) Handles btnConvertir.Click
        ' Mostrar opciones de conversión según el tipo de documento actual
        Dim documentoId As Integer = Convert.ToInt32(hfDocumentoId.Value)
        Dim ds As DataSet = VentasBLL.ObtenerDocumento(documentoId)

        If ds.Tables.Count > 0 AndAlso ds.Tables(0).Rows.Count > 0 Then
            Dim tipoActual As String = ds.Tables(0).Rows(0)("TipoDocumento").ToString()

            Select Case tipoActual
                Case "COT"
                    ' Convertir a Pedido
                    Dim nuevoPedidoId As Integer = VentasBLL.ConvertirDocumento(documentoId, "PED")
                    Response.Redirect("NuevoDocumento.aspx?id=" & nuevoPedidoId.ToString())

                Case "PED"
                    ' Preguntar si Remisión o Factura
                    Dim nuevaFacturaId As Integer = VentasBLL.GenerarFacturaDePedido(documentoId)
                    Response.Redirect("NuevoDocumento.aspx?id=" & nuevaFacturaId.ToString())
            End Select
        End If
    End Sub

    Protected Sub btnCancelar_Click(sender As Object, e As EventArgs) Handles btnCancelar.Click
        Try
            Dim documentoId As Integer = Convert.ToInt32(hfDocumentoId.Value)
            VentasBLL.CancelarDocumento(documentoId)
            CargarDocumento(documentoId)
            MostrarMensaje("Documento cancelado", "warning")

        Catch ex As Exception
            MostrarMensaje("Error: " & ex.Message, "danger")
        End Try
    End Sub

    Private Sub CargarDocumento(documentoId As Integer)
        Dim ds As DataSet = VentasBLL.ObtenerDocumento(documentoId)

        If ds.Tables.Count > 0 AndAlso ds.Tables(0).Rows.Count > 0 Then
            Dim encabezado As DataRow = ds.Tables(0).Rows(0)

            hfDocumentoId.Value = documentoId.ToString()
            ddlTipoDocumento.SelectedValue = encabezado("TipoDocumento").ToString()
            ddlTipoDocumento.Enabled = False
            txtSerie.Text = encabezado("Serie").ToString()
            txtFolio.Text = encabezado("Folio").ToString()
            txtFecha.Text = Convert.ToDateTime(encabezado("Fecha")).ToString("yyyy-MM-dd")
            ddlCliente.SelectedValue = encabezado("ClienteId").ToString()
            txtClienteRFC.Text = encabezado("ClienteRFC").ToString()
            ddlMoneda.SelectedValue = encabezado("MonedaClave").ToString()
            txtTipoCambio.Text = Convert.ToDecimal(encabezado("TipoCambio")).ToString("F2")

            If encabezado("FormaPagoClave") IsNot DBNull.Value Then
                ddlFormaPago.SelectedValue = encabezado("FormaPagoClave").ToString()
            End If

            If encabezado("MetodoPagoClave") IsNot DBNull.Value Then
                ddlMetodoPago.SelectedValue = encabezado("MetodoPagoClave").ToString()
            End If

            txtCondicionesPago.Text = encabezado("CondicionesPago").ToString()
            txtObservaciones.Text = encabezado("Observaciones").ToString()

            ' Totales
            lblSubtotal.Text = Convert.ToDecimal(encabezado("Subtotal")).ToString("C2")
            lblDescuento.Text = Convert.ToDecimal(encabezado("Descuento")).ToString("C2")
            lblIVA.Text = Convert.ToDecimal(encabezado("IVA")).ToString("C2")
            lblIEPS.Text = Convert.ToDecimal(encabezado("IEPS")).ToString("C2")
            lblTotal.Text = Convert.ToDecimal(encabezado("Total")).ToString("C2")

            ' Estatus
            Dim estatus As String = encabezado("Estatus").ToString()
            Select Case estatus
                Case "B" : txtEstatus.Text = "Borrador"
                Case "E" : txtEstatus.Text = "Emitido"
                Case "C" : txtEstatus.Text = "Cancelado"
                Case "P" : txtEstatus.Text = "Pagado"
                Case "A" : txtEstatus.Text = "Parcialmente Pagado"
            End Select

            ' Mostrar botones según estatus y tipo
            btnConvertir.Visible = (estatus = "E" AndAlso (encabezado("TipoDocumento").ToString() = "COT" OrElse encabezado("TipoDocumento").ToString() = "PED"))
            btnGenerarCFDI.Visible = (estatus = "E" AndAlso encabezado("TipoDocumento").ToString() = "FAC")
            btnCancelar.Visible = (estatus = "E")
            btnEmitir.Visible = (estatus = "B")

            ' Actualizar título
            Select Case encabezado("TipoDocumento").ToString()
                Case "COT" : litTitulo.Text = "Cotización " & encabezado("Serie").ToString() & "-" & encabezado("Folio").ToString()
                Case "PED" : litTitulo.Text = "Pedido " & encabezado("Serie").ToString() & "-" & encabezado("Folio").ToString()
                Case "REM" : litTitulo.Text = "Remisión " & encabezado("Serie").ToString() & "-" & encabezado("Folio").ToString()
                Case "FAC" : litTitulo.Text = "Factura " & encabezado("Serie").ToString() & "-" & encabezado("Folio").ToString()
            End Select

            ' Cargar detalle
            If ds.Tables.Count > 1 Then
                gvDetalle.DataSource = ds.Tables(1)
                gvDetalle.DataBind()
            End If
        End If
    End Sub

    Private Sub MostrarMensaje(mensaje As String, tipo As String)
        pnlMensaje.CssClass = "alert alert-" & tipo & " alert-dismissible fade show"
        litMensaje.Text = mensaje
        pnlMensaje.Visible = True
    End Sub

End Class
