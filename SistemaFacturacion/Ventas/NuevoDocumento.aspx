<%@ Page Title="Documento de Venta" Language="VB" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeFile="NuevoDocumento.aspx.vb" Inherits="Ventas_NuevoDocumento" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" Runat="Server">
    <h2>
        <i class="bi bi-file-text"></i>
        <asp:Literal ID="litTitulo" runat="server">Nuevo Documento de Venta</asp:Literal>
    </h2>
    <hr />

    <!-- Mensajes -->
    <asp:Panel ID="pnlMensaje" runat="server" Visible="false" CssClass="alert alert-dismissible fade show">
        <asp:Literal ID="litMensaje" runat="server"></asp:Literal>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <asp:HiddenField ID="hfDocumentoId" runat="server" Value="0" />

    <!-- Encabezado del Documento -->
    <div class="card mb-3">
        <div class="card-header bg-primary text-white">
            <i class="bi bi-info-circle"></i> Datos del Documento
        </div>
        <div class="card-body">
            <div class="row mb-3">
                <div class="col-md-3">
                    <label class="form-label">Tipo de Documento *</label>
                    <asp:DropDownList ID="ddlTipoDocumento" runat="server" CssClass="form-select" AutoPostBack="true">
                        <asp:ListItem Value="COT" Text="Cotización"></asp:ListItem>
                        <asp:ListItem Value="PED" Text="Pedido"></asp:ListItem>
                        <asp:ListItem Value="REM" Text="Remisión"></asp:ListItem>
                        <asp:ListItem Value="FAC" Text="Factura"></asp:ListItem>
                    </asp:DropDownList>
                </div>
                <div class="col-md-2">
                    <label class="form-label">Serie</label>
                    <asp:TextBox ID="txtSerie" runat="server" CssClass="form-control" ReadOnly="true"></asp:TextBox>
                </div>
                <div class="col-md-2">
                    <label class="form-label">Folio</label>
                    <asp:TextBox ID="txtFolio" runat="server" CssClass="form-control" ReadOnly="true" Text="(Nuevo)"></asp:TextBox>
                </div>
                <div class="col-md-2">
                    <label class="form-label">Fecha *</label>
                    <asp:TextBox ID="txtFecha" runat="server" CssClass="form-control" TextMode="Date"></asp:TextBox>
                </div>
                <div class="col-md-3">
                    <label class="form-label">Estatus</label>
                    <asp:TextBox ID="txtEstatus" runat="server" CssClass="form-control" ReadOnly="true" Text="Borrador"></asp:TextBox>
                </div>
            </div>
            <div class="row mb-3">
                <div class="col-md-6">
                    <label class="form-label">Cliente *</label>
                    <asp:DropDownList ID="ddlCliente" runat="server" CssClass="form-select" AutoPostBack="true">
                    </asp:DropDownList>
                </div>
                <div class="col-md-3">
                    <label class="form-label">RFC</label>
                    <asp:TextBox ID="txtClienteRFC" runat="server" CssClass="form-control" ReadOnly="true"></asp:TextBox>
                </div>
                <div class="col-md-3">
                    <label class="form-label">Régimen Fiscal</label>
                    <asp:TextBox ID="txtClienteRegimen" runat="server" CssClass="form-control" ReadOnly="true"></asp:TextBox>
                </div>
            </div>
            <div class="row mb-3">
                <div class="col-md-2">
                    <label class="form-label">Moneda</label>
                    <asp:DropDownList ID="ddlMoneda" runat="server" CssClass="form-select">
                    </asp:DropDownList>
                </div>
                <div class="col-md-2">
                    <label class="form-label">Tipo Cambio</label>
                    <asp:TextBox ID="txtTipoCambio" runat="server" CssClass="form-control" Text="1.00"></asp:TextBox>
                </div>
                <div class="col-md-2">
                    <label class="form-label">Forma de Pago</label>
                    <asp:DropDownList ID="ddlFormaPago" runat="server" CssClass="form-select">
                    </asp:DropDownList>
                </div>
                <div class="col-md-2">
                    <label class="form-label">Método de Pago</label>
                    <asp:DropDownList ID="ddlMetodoPago" runat="server" CssClass="form-select">
                    </asp:DropDownList>
                </div>
                <div class="col-md-4">
                    <label class="form-label">Condiciones de Pago</label>
                    <asp:TextBox ID="txtCondicionesPago" runat="server" CssClass="form-control" MaxLength="200"></asp:TextBox>
                </div>
            </div>
        </div>
    </div>

    <!-- Detalle de Artículos -->
    <div class="card mb-3">
        <div class="card-header bg-secondary text-white">
            <i class="bi bi-list"></i> Detalle de Artículos
        </div>
        <div class="card-body">
            <!-- Agregar artículo -->
            <div class="row mb-3 bg-light p-2 rounded">
                <div class="col-md-4">
                    <label class="form-label">Artículo</label>
                    <asp:DropDownList ID="ddlArticulo" runat="server" CssClass="form-select" AutoPostBack="true">
                    </asp:DropDownList>
                </div>
                <div class="col-md-2">
                    <label class="form-label">Cantidad</label>
                    <asp:TextBox ID="txtCantidad" runat="server" CssClass="form-control" TextMode="Number" Text="1"></asp:TextBox>
                </div>
                <div class="col-md-2">
                    <label class="form-label">Precio Unit.</label>
                    <asp:TextBox ID="txtPrecioUnitario" runat="server" CssClass="form-control"></asp:TextBox>
                </div>
                <div class="col-md-2">
                    <label class="form-label">Descuento</label>
                    <asp:TextBox ID="txtDescuento" runat="server" CssClass="form-control" Text="0"></asp:TextBox>
                </div>
                <div class="col-md-2">
                    <label class="form-label">&nbsp;</label>
                    <asp:Button ID="btnAgregarArticulo" runat="server" Text="Agregar" CssClass="btn btn-success d-block w-100" />
                </div>
            </div>

            <!-- Grid de Detalle -->
            <asp:GridView ID="gvDetalle" runat="server" CssClass="table table-striped"
                AutoGenerateColumns="false" DataKeyNames="DocumentoVentaDetalleId"
                EmptyDataText="No hay artículos en el documento">
                <Columns>
                    <asp:BoundField DataField="ArticuloCodigo" HeaderText="Código" />
                    <asp:BoundField DataField="Descripcion" HeaderText="Descripción" />
                    <asp:BoundField DataField="Cantidad" HeaderText="Cantidad" DataFormatString="{0:N2}" />
                    <asp:BoundField DataField="PrecioUnitario" HeaderText="P. Unitario" DataFormatString="{0:C2}" />
                    <asp:BoundField DataField="Descuento" HeaderText="Descuento" DataFormatString="{0:C2}" />
                    <asp:BoundField DataField="Subtotal" HeaderText="Subtotal" DataFormatString="{0:C2}" />
                    <asp:BoundField DataField="IVA" HeaderText="IVA" DataFormatString="{0:C2}" />
                    <asp:BoundField DataField="TotalLinea" HeaderText="Total" DataFormatString="{0:C2}" />
                    <asp:TemplateField HeaderText="">
                        <ItemTemplate>
                            <asp:LinkButton ID="lnkEliminar" runat="server" CommandName="EliminarLinea"
                                CommandArgument='<%# Eval("DocumentoVentaDetalleId") %>'
                                CssClass="btn btn-sm btn-outline-danger" ToolTip="Eliminar"
                                OnClientClick="return confirm('¿Eliminar esta línea?');">
                                <i class="bi bi-trash"></i>
                            </asp:LinkButton>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>

    <!-- Totales -->
    <div class="row">
        <div class="col-md-6">
            <label class="form-label">Observaciones</label>
            <asp:TextBox ID="txtObservaciones" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="3"></asp:TextBox>
        </div>
        <div class="col-md-6">
            <table class="table table-bordered">
                <tr>
                    <td><strong>Subtotal:</strong></td>
                    <td class="text-end"><asp:Label ID="lblSubtotal" runat="server" Text="$0.00"></asp:Label></td>
                </tr>
                <tr>
                    <td><strong>Descuento:</strong></td>
                    <td class="text-end"><asp:Label ID="lblDescuento" runat="server" Text="$0.00"></asp:Label></td>
                </tr>
                <tr>
                    <td><strong>IVA:</strong></td>
                    <td class="text-end"><asp:Label ID="lblIVA" runat="server" Text="$0.00"></asp:Label></td>
                </tr>
                <tr>
                    <td><strong>IEPS:</strong></td>
                    <td class="text-end"><asp:Label ID="lblIEPS" runat="server" Text="$0.00"></asp:Label></td>
                </tr>
                <tr class="table-primary">
                    <td><strong>TOTAL:</strong></td>
                    <td class="text-end"><strong><asp:Label ID="lblTotal" runat="server" Text="$0.00"></asp:Label></strong></td>
                </tr>
            </table>
        </div>
    </div>

    <!-- Botones de Acción -->
    <div class="row mt-3">
        <div class="col-md-12">
            <asp:Button ID="btnGuardar" runat="server" Text="Guardar Borrador" CssClass="btn btn-secondary" />
            <asp:Button ID="btnEmitir" runat="server" Text="Emitir Documento" CssClass="btn btn-primary" />
            <asp:Button ID="btnConvertir" runat="server" Text="Convertir a..." CssClass="btn btn-info" Visible="false" />
            <asp:Button ID="btnGenerarCFDI" runat="server" Text="Generar CFDI" CssClass="btn btn-success" Visible="false" />
            <asp:Button ID="btnCancelar" runat="server" Text="Cancelar" CssClass="btn btn-outline-danger"
                OnClientClick="return confirm('¿Está seguro de cancelar este documento?');" Visible="false" />
            <a href="Facturas.aspx" class="btn btn-outline-secondary">Volver</a>
        </div>
    </div>

</asp:Content>

<asp:Content ID="Content3" ContentPlaceHolderID="scripts" Runat="Server">
</asp:Content>
