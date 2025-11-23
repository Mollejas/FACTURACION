<%@ Page Title="Cobranza" Language="VB" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeFile="Cobranza.aspx.vb" Inherits="Cobranza_Cobranza" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" Runat="Server">
    <h2><i class="bi bi-cash-coin"></i> Registro de Cobranza</h2>
    <hr />

    <asp:Panel ID="pnlMensaje" runat="server" Visible="false" CssClass="alert alert-dismissible fade show">
        <asp:Literal ID="litMensaje" runat="server"></asp:Literal>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <!-- Datos del Pago -->
    <div class="card mb-3">
        <div class="card-header bg-success text-white">
            <i class="bi bi-wallet2"></i> Datos del Pago
        </div>
        <div class="card-body">
            <div class="row mb-3">
                <div class="col-md-4">
                    <label class="form-label">Cliente *</label>
                    <asp:DropDownList ID="ddlCliente" runat="server" CssClass="form-select" AutoPostBack="true">
                    </asp:DropDownList>
                </div>
                <div class="col-md-2">
                    <label class="form-label">Fecha *</label>
                    <asp:TextBox ID="txtFecha" runat="server" CssClass="form-control" TextMode="Date"></asp:TextBox>
                </div>
                <div class="col-md-2">
                    <label class="form-label">Importe *</label>
                    <asp:TextBox ID="txtImporte" runat="server" CssClass="form-control"></asp:TextBox>
                </div>
                <div class="col-md-2">
                    <label class="form-label">Forma de Pago *</label>
                    <asp:DropDownList ID="ddlFormaPago" runat="server" CssClass="form-select">
                    </asp:DropDownList>
                </div>
                <div class="col-md-2">
                    <label class="form-label">Referencia</label>
                    <asp:TextBox ID="txtReferencia" runat="server" CssClass="form-control" MaxLength="100"></asp:TextBox>
                </div>
            </div>
        </div>
    </div>

    <!-- Documentos Pendientes -->
    <div class="card mb-3">
        <div class="card-header bg-warning">
            <i class="bi bi-file-text"></i> Documentos Pendientes de Pago
        </div>
        <div class="card-body">
            <asp:GridView ID="gvDocumentos" runat="server" CssClass="table table-striped"
                AutoGenerateColumns="false" DataKeyNames="DocumentoVentaId"
                EmptyDataText="No hay documentos pendientes para este cliente">
                <Columns>
                    <asp:TemplateField>
                        <ItemTemplate>
                            <asp:CheckBox ID="chkSeleccionar" runat="server" />
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="TipoDocumento" HeaderText="Tipo" />
                    <asp:BoundField DataField="Serie" HeaderText="Serie" />
                    <asp:BoundField DataField="Folio" HeaderText="Folio" />
                    <asp:BoundField DataField="Fecha" HeaderText="Fecha" DataFormatString="{0:dd/MM/yyyy}" />
                    <asp:BoundField DataField="Total" HeaderText="Total" DataFormatString="{0:C2}" />
                    <asp:BoundField DataField="Saldo" HeaderText="Saldo" DataFormatString="{0:C2}" />
                    <asp:TemplateField HeaderText="Aplicar">
                        <ItemTemplate>
                            <asp:TextBox ID="txtAplicar" runat="server" CssClass="form-control form-control-sm"
                                Text='<%# Eval("Saldo", "{0:F2}") %>' style="width:100px"></asp:TextBox>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>

    <div class="row">
        <div class="col-md-12">
            <asp:Button ID="btnRegistrar" runat="server" Text="Registrar Pago" CssClass="btn btn-success btn-lg" />
            <a href="../Default.aspx" class="btn btn-outline-secondary">Volver</a>
        </div>
    </div>

</asp:Content>
