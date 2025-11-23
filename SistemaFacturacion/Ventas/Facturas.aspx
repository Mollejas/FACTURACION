<%@ Page Title="Facturas" Language="VB" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeFile="Facturas.aspx.vb" Inherits="Ventas_Facturas" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" Runat="Server">
    <h2><i class="bi bi-file-earmark-text"></i> Facturas CFDI</h2>
    <hr />

    <!-- Filtros -->
    <div class="row mb-3">
        <div class="col-md-2">
            <label class="form-label">Desde</label>
            <asp:TextBox ID="txtFechaInicio" runat="server" CssClass="form-control" TextMode="Date"></asp:TextBox>
        </div>
        <div class="col-md-2">
            <label class="form-label">Hasta</label>
            <asp:TextBox ID="txtFechaFin" runat="server" CssClass="form-control" TextMode="Date"></asp:TextBox>
        </div>
        <div class="col-md-3">
            <label class="form-label">Cliente</label>
            <asp:DropDownList ID="ddlCliente" runat="server" CssClass="form-select">
            </asp:DropDownList>
        </div>
        <div class="col-md-2">
            <label class="form-label">Estatus</label>
            <asp:DropDownList ID="ddlEstatus" runat="server" CssClass="form-select">
                <asp:ListItem Value="" Text="Todos"></asp:ListItem>
                <asp:ListItem Value="B" Text="Borrador"></asp:ListItem>
                <asp:ListItem Value="E" Text="Emitido"></asp:ListItem>
                <asp:ListItem Value="P" Text="Pagado"></asp:ListItem>
                <asp:ListItem Value="C" Text="Cancelado"></asp:ListItem>
            </asp:DropDownList>
        </div>
        <div class="col-md-3">
            <label class="form-label">&nbsp;</label>
            <div>
                <asp:Button ID="btnBuscar" runat="server" Text="Buscar" CssClass="btn btn-secondary" />
                <a href="NuevoDocumento.aspx?tipo=FAC" class="btn btn-primary">Nueva Factura</a>
            </div>
        </div>
    </div>

    <!-- Grid -->
    <asp:GridView ID="gvFacturas" runat="server" CssClass="table table-striped table-hover"
        AutoGenerateColumns="false" DataKeyNames="DocumentoVentaId"
        AllowPaging="true" PageSize="20" EmptyDataText="No se encontraron facturas">
        <Columns>
            <asp:BoundField DataField="Serie" HeaderText="Serie" />
            <asp:BoundField DataField="Folio" HeaderText="Folio" />
            <asp:BoundField DataField="Fecha" HeaderText="Fecha" DataFormatString="{0:dd/MM/yyyy}" />
            <asp:BoundField DataField="ClienteNombre" HeaderText="Cliente" />
            <asp:BoundField DataField="Total" HeaderText="Total" DataFormatString="{0:C2}" />
            <asp:BoundField DataField="Saldo" HeaderText="Saldo" DataFormatString="{0:C2}" />
            <asp:TemplateField HeaderText="Estatus">
                <ItemTemplate>
                    <%# GetEstatusTexto(Eval("Estatus").ToString()) %>
                </ItemTemplate>
            </asp:TemplateField>
            <asp:TemplateField HeaderText="Acciones">
                <ItemTemplate>
                    <a href='NuevoDocumento.aspx?id=<%# Eval("DocumentoVentaId") %>' class="btn btn-sm btn-outline-primary">
                        <i class="bi bi-eye"></i>
                    </a>
                </ItemTemplate>
            </asp:TemplateField>
        </Columns>
        <PagerStyle CssClass="pagination justify-content-center" />
    </asp:GridView>

</asp:Content>
