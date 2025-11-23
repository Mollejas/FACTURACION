<%@ Page Title="Inicio" Language="VB" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeFile="Default.aspx.vb" Inherits="_Default" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" Runat="Server">
    <div class="text-center mb-4">
        <h1><i class="bi bi-receipt"></i> Sistema de Facturación CFDI 4.0</h1>
        <p class="lead">Gestión integral de ventas, compras y facturación electrónica</p>
    </div>

    <!-- Accesos Rápidos -->
    <div class="row">
        <div class="col-md-3 mb-3">
            <div class="card text-white bg-primary h-100">
                <div class="card-body text-center">
                    <i class="bi bi-file-text" style="font-size: 3rem;"></i>
                    <h5 class="card-title mt-2">Nueva Cotización</h5>
                    <a href="Ventas/NuevoDocumento.aspx?tipo=COT" class="btn btn-light btn-sm">Crear</a>
                </div>
            </div>
        </div>
        <div class="col-md-3 mb-3">
            <div class="card text-white bg-success h-100">
                <div class="card-body text-center">
                    <i class="bi bi-file-earmark-text" style="font-size: 3rem;"></i>
                    <h5 class="card-title mt-2">Nueva Factura</h5>
                    <a href="Ventas/NuevoDocumento.aspx?tipo=FAC" class="btn btn-light btn-sm">Crear</a>
                </div>
            </div>
        </div>
        <div class="col-md-3 mb-3">
            <div class="card text-white bg-info h-100">
                <div class="card-body text-center">
                    <i class="bi bi-cash-coin" style="font-size: 3rem;"></i>
                    <h5 class="card-title mt-2">Registrar Pago</h5>
                    <a href="Cobranza/Cobranza.aspx" class="btn btn-light btn-sm">Ir</a>
                </div>
            </div>
        </div>
        <div class="col-md-3 mb-3">
            <div class="card text-white bg-secondary h-100">
                <div class="card-body text-center">
                    <i class="bi bi-people" style="font-size: 3rem;"></i>
                    <h5 class="card-title mt-2">Clientes</h5>
                    <a href="Catalogos/Clientes.aspx" class="btn btn-light btn-sm">Administrar</a>
                </div>
            </div>
        </div>
    </div>

    <hr />

    <!-- Resumen -->
    <div class="row">
        <div class="col-md-6">
            <div class="card">
                <div class="card-header">
                    <i class="bi bi-graph-up"></i> Documentos Recientes
                </div>
                <div class="card-body">
                    <asp:GridView ID="gvRecientes" runat="server" CssClass="table table-sm"
                        AutoGenerateColumns="false" EmptyDataText="No hay documentos recientes">
                        <Columns>
                            <asp:BoundField DataField="TipoDocumento" HeaderText="Tipo" />
                            <asp:BoundField DataField="Serie" HeaderText="Serie" />
                            <asp:BoundField DataField="Folio" HeaderText="Folio" />
                            <asp:BoundField DataField="ClienteNombre" HeaderText="Cliente" />
                            <asp:BoundField DataField="Total" HeaderText="Total" DataFormatString="{0:C2}" />
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>
        <div class="col-md-6">
            <div class="card">
                <div class="card-header">
                    <i class="bi bi-info-circle"></i> Información del Sistema
                </div>
                <div class="card-body">
                    <table class="table table-borderless">
                        <tr>
                            <td><strong>Empresa:</strong></td>
                            <td><asp:Label ID="lblEmpresa" runat="server"></asp:Label></td>
                        </tr>
                        <tr>
                            <td><strong>RFC:</strong></td>
                            <td><asp:Label ID="lblRFC" runat="server"></asp:Label></td>
                        </tr>
                        <tr>
                            <td><strong>Versión CFDI:</strong></td>
                            <td>4.0</td>
                        </tr>
                    </table>
                </div>
            </div>
        </div>
    </div>

</asp:Content>
