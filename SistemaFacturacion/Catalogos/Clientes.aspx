<%@ Page Title="Clientes" Language="VB" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeFile="Clientes.aspx.vb" Inherits="Catalogos_Clientes" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" Runat="Server">
    <h2><i class="bi bi-people"></i> Catálogo de Clientes</h2>
    <hr />

    <!-- Mensajes -->
    <asp:Panel ID="pnlMensaje" runat="server" Visible="false" CssClass="alert alert-dismissible fade show">
        <asp:Literal ID="litMensaje" runat="server"></asp:Literal>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <!-- Filtros y Búsqueda -->
    <div class="row mb-3">
        <div class="col-md-4">
            <div class="input-group">
                <asp:TextBox ID="txtBuscar" runat="server" CssClass="form-control" placeholder="Buscar..."></asp:TextBox>
                <asp:Button ID="btnBuscar" runat="server" Text="Buscar" CssClass="btn btn-secondary" />
            </div>
        </div>
        <div class="col-md-2">
            <asp:DropDownList ID="ddlEstatus" runat="server" CssClass="form-select" AutoPostBack="true">
                <asp:ListItem Value="A" Text="Activos"></asp:ListItem>
                <asp:ListItem Value="I" Text="Inactivos"></asp:ListItem>
                <asp:ListItem Value="" Text="Todos"></asp:ListItem>
            </asp:DropDownList>
        </div>
        <div class="col-md-6 text-end">
            <asp:Button ID="btnNuevo" runat="server" Text="Nuevo Cliente" CssClass="btn btn-primary" />
        </div>
    </div>

    <!-- Grid de Clientes -->
    <asp:GridView ID="gvClientes" runat="server" CssClass="table table-striped table-hover"
        AutoGenerateColumns="false" DataKeyNames="ClienteId" AllowPaging="true" PageSize="15"
        EmptyDataText="No se encontraron clientes">
        <Columns>
            <asp:BoundField DataField="Codigo" HeaderText="Código" />
            <asp:BoundField DataField="NombreComercial" HeaderText="Nombre Comercial" />
            <asp:BoundField DataField="RFC" HeaderText="RFC" />
            <asp:BoundField DataField="Telefono" HeaderText="Teléfono" />
            <asp:BoundField DataField="Email" HeaderText="Email" />
            <asp:BoundField DataField="RegimenFiscalDesc" HeaderText="Régimen Fiscal" />
            <asp:TemplateField HeaderText="Acciones">
                <ItemTemplate>
                    <asp:LinkButton ID="lnkEditar" runat="server" CommandName="Editar" CommandArgument='<%# Eval("ClienteId") %>'
                        CssClass="btn btn-sm btn-outline-primary" ToolTip="Editar">
                        <i class="bi bi-pencil"></i>
                    </asp:LinkButton>
                    <asp:LinkButton ID="lnkEliminar" runat="server" CommandName="Eliminar" CommandArgument='<%# Eval("ClienteId") %>'
                        CssClass="btn btn-sm btn-outline-danger" ToolTip="Eliminar"
                        OnClientClick="return confirm('¿Está seguro de eliminar este cliente?');">
                        <i class="bi bi-trash"></i>
                    </asp:LinkButton>
                </ItemTemplate>
            </asp:TemplateField>
        </Columns>
        <PagerStyle CssClass="pagination justify-content-center" />
    </asp:GridView>

    <!-- Modal de Edición -->
    <div class="modal fade" id="modalCliente" tabindex="-1">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">
                        <asp:Literal ID="litTituloModal" runat="server">Nuevo Cliente</asp:Literal>
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <asp:HiddenField ID="hfClienteId" runat="server" Value="0" />

                    <!-- Datos Generales -->
                    <h6 class="border-bottom pb-2">Datos Generales</h6>
                    <div class="row mb-3">
                        <div class="col-md-3">
                            <label class="form-label">Código *</label>
                            <asp:TextBox ID="txtCodigo" runat="server" CssClass="form-control" MaxLength="20"></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfvCodigo" runat="server" ControlToValidate="txtCodigo"
                                ErrorMessage="Código requerido" CssClass="text-danger" ValidationGroup="Cliente" Display="Dynamic">
                            </asp:RequiredFieldValidator>
                        </div>
                        <div class="col-md-9">
                            <label class="form-label">Nombre Comercial *</label>
                            <asp:TextBox ID="txtNombreComercial" runat="server" CssClass="form-control" MaxLength="300"></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfvNombre" runat="server" ControlToValidate="txtNombreComercial"
                                ErrorMessage="Nombre requerido" CssClass="text-danger" ValidationGroup="Cliente" Display="Dynamic">
                            </asp:RequiredFieldValidator>
                        </div>
                    </div>

                    <!-- Datos Fiscales -->
                    <h6 class="border-bottom pb-2 mt-3">Datos Fiscales (CFDI 4.0)</h6>
                    <div class="row mb-3">
                        <div class="col-md-6">
                            <label class="form-label">Razón Social *</label>
                            <asp:TextBox ID="txtRazonSocial" runat="server" CssClass="form-control" MaxLength="300"></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfvRazonSocial" runat="server" ControlToValidate="txtRazonSocial"
                                ErrorMessage="Razón social requerida" CssClass="text-danger" ValidationGroup="Cliente" Display="Dynamic">
                            </asp:RequiredFieldValidator>
                        </div>
                        <div class="col-md-3">
                            <label class="form-label">RFC *</label>
                            <asp:TextBox ID="txtRFC" runat="server" CssClass="form-control" MaxLength="13"></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfvRFC" runat="server" ControlToValidate="txtRFC"
                                ErrorMessage="RFC requerido" CssClass="text-danger" ValidationGroup="Cliente" Display="Dynamic">
                            </asp:RequiredFieldValidator>
                        </div>
                        <div class="col-md-3">
                            <label class="form-label">Código Postal *</label>
                            <asp:TextBox ID="txtCodigoPostal" runat="server" CssClass="form-control" MaxLength="5"></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfvCP" runat="server" ControlToValidate="txtCodigoPostal"
                                ErrorMessage="CP requerido" CssClass="text-danger" ValidationGroup="Cliente" Display="Dynamic">
                            </asp:RequiredFieldValidator>
                        </div>
                    </div>
                    <div class="row mb-3">
                        <div class="col-md-6">
                            <label class="form-label">Régimen Fiscal *</label>
                            <asp:DropDownList ID="ddlRegimenFiscal" runat="server" CssClass="form-select">
                            </asp:DropDownList>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Uso de CFDI *</label>
                            <asp:DropDownList ID="ddlUsoCFDI" runat="server" CssClass="form-select">
                            </asp:DropDownList>
                        </div>
                    </div>

                    <!-- Dirección -->
                    <h6 class="border-bottom pb-2 mt-3">Dirección</h6>
                    <div class="row mb-3">
                        <div class="col-md-6">
                            <label class="form-label">Calle</label>
                            <asp:TextBox ID="txtCalle" runat="server" CssClass="form-control" MaxLength="200"></asp:TextBox>
                        </div>
                        <div class="col-md-3">
                            <label class="form-label">Núm. Exterior</label>
                            <asp:TextBox ID="txtNumExterior" runat="server" CssClass="form-control" MaxLength="50"></asp:TextBox>
                        </div>
                        <div class="col-md-3">
                            <label class="form-label">Núm. Interior</label>
                            <asp:TextBox ID="txtNumInterior" runat="server" CssClass="form-control" MaxLength="50"></asp:TextBox>
                        </div>
                    </div>
                    <div class="row mb-3">
                        <div class="col-md-4">
                            <label class="form-label">Colonia</label>
                            <asp:TextBox ID="txtColonia" runat="server" CssClass="form-control" MaxLength="200"></asp:TextBox>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label">Municipio</label>
                            <asp:TextBox ID="txtMunicipio" runat="server" CssClass="form-control" MaxLength="200"></asp:TextBox>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label">Estado</label>
                            <asp:TextBox ID="txtEstado" runat="server" CssClass="form-control" MaxLength="100"></asp:TextBox>
                        </div>
                    </div>

                    <!-- Contacto -->
                    <h6 class="border-bottom pb-2 mt-3">Contacto</h6>
                    <div class="row mb-3">
                        <div class="col-md-4">
                            <label class="form-label">Teléfono</label>
                            <asp:TextBox ID="txtTelefono" runat="server" CssClass="form-control" MaxLength="50"></asp:TextBox>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label">Email</label>
                            <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" MaxLength="100"></asp:TextBox>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label">Contacto</label>
                            <asp:TextBox ID="txtContacto" runat="server" CssClass="form-control" MaxLength="200"></asp:TextBox>
                        </div>
                    </div>

                    <!-- Crédito -->
                    <h6 class="border-bottom pb-2 mt-3">Condiciones de Crédito</h6>
                    <div class="row mb-3">
                        <div class="col-md-4">
                            <label class="form-label">Límite de Crédito</label>
                            <asp:TextBox ID="txtLimiteCredito" runat="server" CssClass="form-control" TextMode="Number" Text="0"></asp:TextBox>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label">Días de Crédito</label>
                            <asp:TextBox ID="txtDiasCredito" runat="server" CssClass="form-control" TextMode="Number" Text="0"></asp:TextBox>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label">Estatus</label>
                            <asp:DropDownList ID="ddlEstatusCliente" runat="server" CssClass="form-select">
                                <asp:ListItem Value="A" Text="Activo"></asp:ListItem>
                                <asp:ListItem Value="I" Text="Inactivo"></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                    <asp:Button ID="btnGuardar" runat="server" Text="Guardar" CssClass="btn btn-primary" ValidationGroup="Cliente" />
                </div>
            </div>
        </div>
    </div>

</asp:Content>

<asp:Content ID="Content3" ContentPlaceHolderID="scripts" Runat="Server">
    <script>
        var modalCliente = null;
        function mostrarModal() {
            if (!modalCliente) {
                modalCliente = new bootstrap.Modal(document.getElementById('modalCliente'));
            }
            modalCliente.show();
        }
        function cerrarModal() {
            if (modalCliente) {
                modalCliente.hide();
            }
        }
    </script>
</asp:Content>
