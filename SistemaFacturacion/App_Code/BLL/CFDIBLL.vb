' =====================================================================
' Generador de CFDI 4.0 - México
' Sistema de Facturación
' =====================================================================

Imports System.Data
Imports System.Text
Imports System.Xml
Imports System.Security.Cryptography
Imports System.Security.Cryptography.X509Certificates
Imports DAL

Namespace BLL

    ''' <summary>
    ''' Generador de CFDI 4.0 según especificaciones del SAT de México
    ''' </summary>
    Public Class GeneradorCFDI

        Private Const NAMESPACE_CFDI As String = "http://www.sat.gob.mx/cfd/4"
        Private Const NAMESPACE_XSI As String = "http://www.w3.org/2001/XMLSchema-instance"
        Private Const SCHEMA_LOCATION As String = "http://www.sat.gob.mx/cfd/4 http://www.sat.gob.mx/sitio_internet/cfd/4/cfdv40.xsd"

        ''' <summary>
        ''' Genera el XML del CFDI 4.0 para una factura
        ''' </summary>
        Public Shared Function GenerarXML(documentoVentaId As Integer) As String
            ' Obtener datos del documento
            Dim dsDocumento As DataSet = DocumentosVentasDAL.Obtener(documentoVentaId)
            If dsDocumento.Tables.Count = 0 OrElse dsDocumento.Tables(0).Rows.Count = 0 Then
                Throw New Exception("No se encontró el documento de venta")
            End If

            Dim encabezado As DataRow = dsDocumento.Tables(0).Rows(0)
            Dim detalle As DataTable = dsDocumento.Tables(1)

            ' Obtener datos del CFDI
            Dim dtCFDI As DataTable = CFDIDAL.ObtenerPorDocumento(documentoVentaId)
            If dtCFDI.Rows.Count = 0 Then
                Throw New Exception("No se encontró el registro CFDI para el documento")
            End If

            Dim cfdiData As DataRow = dtCFDI.Rows(0)

            ' Crear documento XML
            Dim settings As New XmlWriterSettings()
            settings.Indent = True
            settings.Encoding = Encoding.UTF8

            Dim sb As New StringBuilder()
            Using writer As XmlWriter = XmlWriter.Create(sb, settings)

                ' Inicio del documento
                writer.WriteStartDocument()

                ' Nodo principal: cfdi:Comprobante
                writer.WriteStartElement("cfdi", "Comprobante", NAMESPACE_CFDI)
                writer.WriteAttributeString("xmlns", "xsi", Nothing, NAMESPACE_XSI)
                writer.WriteAttributeString("xsi", "schemaLocation", NAMESPACE_XSI, SCHEMA_LOCATION)

                ' Atributos del Comprobante
                writer.WriteAttributeString("Version", "4.0")
                writer.WriteAttributeString("Serie", cfdiData("Serie").ToString())
                writer.WriteAttributeString("Folio", cfdiData("Folio").ToString())
                writer.WriteAttributeString("Fecha", FormatearFechaCFDI(Convert.ToDateTime(cfdiData("Fecha"))))
                writer.WriteAttributeString("FormaPago", cfdiData("FormaPago").ToString())
                writer.WriteAttributeString("NoCertificado", If(cfdiData("NoCertificadoCFD") IsNot DBNull.Value, cfdiData("NoCertificadoCFD").ToString(), ""))
                writer.WriteAttributeString("CondicionesDePago", If(cfdiData("CondicionesPago") IsNot DBNull.Value, cfdiData("CondicionesPago").ToString(), ""))
                writer.WriteAttributeString("SubTotal", FormatearImporte(Convert.ToDecimal(cfdiData("Subtotal"))))

                If Convert.ToDecimal(cfdiData("Descuento")) > 0 Then
                    writer.WriteAttributeString("Descuento", FormatearImporte(Convert.ToDecimal(cfdiData("Descuento"))))
                End If

                writer.WriteAttributeString("Moneda", cfdiData("Moneda").ToString())

                If cfdiData("Moneda").ToString() <> "MXN" Then
                    writer.WriteAttributeString("TipoCambio", FormatearTipoCambio(Convert.ToDecimal(cfdiData("TipoCambio"))))
                End If

                writer.WriteAttributeString("Total", FormatearImporte(Convert.ToDecimal(cfdiData("Total"))))
                writer.WriteAttributeString("TipoDeComprobante", cfdiData("TipoComprobante").ToString())
                writer.WriteAttributeString("Exportacion", cfdiData("Exportacion").ToString())
                writer.WriteAttributeString("MetodoPago", cfdiData("MetodoPago").ToString())
                writer.WriteAttributeString("LugarExpedicion", cfdiData("LugarExpedicion").ToString())

                ' Nodo Emisor
                writer.WriteStartElement("cfdi", "Emisor", NAMESPACE_CFDI)
                writer.WriteAttributeString("Rfc", cfdiData("EmisorRFC").ToString())
                writer.WriteAttributeString("Nombre", cfdiData("EmisorNombre").ToString())
                writer.WriteAttributeString("RegimenFiscal", cfdiData("EmisorRegimenFiscal").ToString())
                writer.WriteEndElement() ' Emisor

                ' Nodo Receptor
                writer.WriteStartElement("cfdi", "Receptor", NAMESPACE_CFDI)
                writer.WriteAttributeString("Rfc", cfdiData("ReceptorRFC").ToString())
                writer.WriteAttributeString("Nombre", cfdiData("ReceptorNombre").ToString())
                writer.WriteAttributeString("DomicilioFiscalReceptor", cfdiData("ReceptorDomicilioFiscal").ToString())
                writer.WriteAttributeString("RegimenFiscalReceptor", cfdiData("ReceptorRegimenFiscal").ToString())
                writer.WriteAttributeString("UsoCFDI", cfdiData("ReceptorUsoCFDI").ToString())
                writer.WriteEndElement() ' Receptor

                ' Nodo Conceptos
                writer.WriteStartElement("cfdi", "Conceptos", NAMESPACE_CFDI)

                Dim totalIVATrasladado As Decimal = 0
                Dim totalIEPSTrasladado As Decimal = 0
                Dim baseIVA As Decimal = 0
                Dim baseIEPS As Decimal = 0

                For Each row As DataRow In detalle.Rows
                    writer.WriteStartElement("cfdi", "Concepto", NAMESPACE_CFDI)
                    writer.WriteAttributeString("ClaveProdServ", row("ClaveProdServSAT").ToString())
                    writer.WriteAttributeString("NoIdentificacion", row("ArticuloCodigo").ToString())
                    writer.WriteAttributeString("Cantidad", FormatearCantidad(Convert.ToDecimal(row("Cantidad"))))
                    writer.WriteAttributeString("ClaveUnidad", row("ClaveUnidadSAT").ToString())
                    writer.WriteAttributeString("Unidad", row("UnidadMedida").ToString())
                    writer.WriteAttributeString("Descripcion", row("Descripcion").ToString())
                    writer.WriteAttributeString("ValorUnitario", FormatearImporte(Convert.ToDecimal(row("PrecioUnitario"))))

                    Dim importe As Decimal = Convert.ToDecimal(row("Cantidad")) * Convert.ToDecimal(row("PrecioUnitario"))
                    writer.WriteAttributeString("Importe", FormatearImporte(importe))

                    If Convert.ToDecimal(row("Descuento")) > 0 Then
                        writer.WriteAttributeString("Descuento", FormatearImporte(Convert.ToDecimal(row("Descuento"))))
                    End If

                    writer.WriteAttributeString("ObjetoImp", "02") ' Sí objeto de impuesto

                    ' Impuestos del concepto
                    Dim subtotalLinea As Decimal = Convert.ToDecimal(row("Subtotal"))
                    Dim ivaLinea As Decimal = Convert.ToDecimal(row("IVA"))
                    Dim iepsLinea As Decimal = Convert.ToDecimal(row("IEPS"))
                    Dim tasaIVA As Decimal = Convert.ToDecimal(row("TasaIVA"))
                    Dim tasaIEPS As Decimal = Convert.ToDecimal(row("TasaIEPS"))

                    writer.WriteStartElement("cfdi", "Impuestos", NAMESPACE_CFDI)
                    writer.WriteStartElement("cfdi", "Traslados", NAMESPACE_CFDI)

                    ' IVA
                    If tasaIVA > 0 Then
                        writer.WriteStartElement("cfdi", "Traslado", NAMESPACE_CFDI)
                        writer.WriteAttributeString("Base", FormatearImporte(subtotalLinea))
                        writer.WriteAttributeString("Impuesto", "002") ' IVA
                        writer.WriteAttributeString("TipoFactor", "Tasa")
                        writer.WriteAttributeString("TasaOCuota", FormatearTasa(tasaIVA / 100))
                        writer.WriteAttributeString("Importe", FormatearImporte(ivaLinea))
                        writer.WriteEndElement() ' Traslado

                        totalIVATrasladado += ivaLinea
                        baseIVA += subtotalLinea
                    End If

                    ' IEPS
                    If tasaIEPS > 0 Then
                        writer.WriteStartElement("cfdi", "Traslado", NAMESPACE_CFDI)
                        writer.WriteAttributeString("Base", FormatearImporte(subtotalLinea))
                        writer.WriteAttributeString("Impuesto", "003") ' IEPS
                        writer.WriteAttributeString("TipoFactor", "Tasa")
                        writer.WriteAttributeString("TasaOCuota", FormatearTasa(tasaIEPS / 100))
                        writer.WriteAttributeString("Importe", FormatearImporte(iepsLinea))
                        writer.WriteEndElement() ' Traslado

                        totalIEPSTrasladado += iepsLinea
                        baseIEPS += subtotalLinea
                    End If

                    writer.WriteEndElement() ' Traslados
                    writer.WriteEndElement() ' Impuestos

                    writer.WriteEndElement() ' Concepto
                Next

                writer.WriteEndElement() ' Conceptos

                ' Nodo Impuestos (totales)
                writer.WriteStartElement("cfdi", "Impuestos", NAMESPACE_CFDI)
                writer.WriteAttributeString("TotalImpuestosTrasladados", FormatearImporte(totalIVATrasladado + totalIEPSTrasladado))

                writer.WriteStartElement("cfdi", "Traslados", NAMESPACE_CFDI)

                If totalIVATrasladado > 0 Then
                    writer.WriteStartElement("cfdi", "Traslado", NAMESPACE_CFDI)
                    writer.WriteAttributeString("Base", FormatearImporte(baseIVA))
                    writer.WriteAttributeString("Impuesto", "002")
                    writer.WriteAttributeString("TipoFactor", "Tasa")
                    writer.WriteAttributeString("TasaOCuota", "0.160000")
                    writer.WriteAttributeString("Importe", FormatearImporte(totalIVATrasladado))
                    writer.WriteEndElement() ' Traslado
                End If

                If totalIEPSTrasladado > 0 Then
                    writer.WriteStartElement("cfdi", "Traslado", NAMESPACE_CFDI)
                    writer.WriteAttributeString("Base", FormatearImporte(baseIEPS))
                    writer.WriteAttributeString("Impuesto", "003")
                    writer.WriteAttributeString("TipoFactor", "Tasa")
                    writer.WriteAttributeString("TasaOCuota", "0.080000")
                    writer.WriteAttributeString("Importe", FormatearImporte(totalIEPSTrasladado))
                    writer.WriteEndElement() ' Traslado
                End If

                writer.WriteEndElement() ' Traslados
                writer.WriteEndElement() ' Impuestos

                writer.WriteEndElement() ' Comprobante
                writer.WriteEndDocument()
            End Using

            Dim xmlGenerado As String = sb.ToString()

            ' Guardar XML en BD
            Dim cfdiId As Integer = Convert.ToInt32(dtCFDI.Rows(0)("CFDIId"))
            CFDIDAL.GuardarXML(cfdiId, xmlGenerado)

            Return xmlGenerado
        End Function

        ''' <summary>
        ''' Formatea fecha para CFDI (ISO 8601)
        ''' </summary>
        Private Shared Function FormatearFechaCFDI(fecha As DateTime) As String
            Return fecha.ToString("yyyy-MM-ddTHH:mm:ss")
        End Function

        ''' <summary>
        ''' Formatea importe con 2 decimales
        ''' </summary>
        Private Shared Function FormatearImporte(importe As Decimal) As String
            Return importe.ToString("F2")
        End Function

        ''' <summary>
        ''' Formatea cantidad con hasta 6 decimales
        ''' </summary>
        Private Shared Function FormatearCantidad(cantidad As Decimal) As String
            Return cantidad.ToString("F6").TrimEnd("0"c).TrimEnd("."c)
        End Function

        ''' <summary>
        ''' Formatea tasa con 6 decimales
        ''' </summary>
        Private Shared Function FormatearTasa(tasa As Decimal) As String
            Return tasa.ToString("F6")
        End Function

        ''' <summary>
        ''' Formatea tipo de cambio
        ''' </summary>
        Private Shared Function FormatearTipoCambio(tipoCambio As Decimal) As String
            Return tipoCambio.ToString("F6")
        End Function

        ''' <summary>
        ''' Genera la cadena original del CFDI para firma
        ''' </summary>
        Public Shared Function GenerarCadenaOriginal(xmlCFDI As String) As String
            ' Aquí se aplicaría la transformación XSLT del SAT
            ' Por simplicidad, se genera una cadena básica
            ' En producción, usar el archivo cadenaoriginal_4_0.xslt del SAT

            Dim doc As New XmlDocument()
            doc.LoadXml(xmlCFDI)

            Dim sb As New StringBuilder()
            sb.Append("||")

            ' Versión
            sb.Append("4.0|")

            ' Datos del comprobante
            Dim nsMgr As New XmlNamespaceManager(doc.NameTable)
            nsMgr.AddNamespace("cfdi", NAMESPACE_CFDI)

            Dim comprobante As XmlNode = doc.SelectSingleNode("//cfdi:Comprobante", nsMgr)
            If comprobante IsNot Nothing Then
                AppendAttribute(sb, comprobante, "Serie")
                AppendAttribute(sb, comprobante, "Folio")
                AppendAttribute(sb, comprobante, "Fecha")
                AppendAttribute(sb, comprobante, "FormaPago")
                AppendAttribute(sb, comprobante, "NoCertificado")
                AppendAttribute(sb, comprobante, "SubTotal")
                AppendAttribute(sb, comprobante, "Descuento")
                AppendAttribute(sb, comprobante, "Moneda")
                AppendAttribute(sb, comprobante, "TipoCambio")
                AppendAttribute(sb, comprobante, "Total")
                AppendAttribute(sb, comprobante, "TipoDeComprobante")
                AppendAttribute(sb, comprobante, "Exportacion")
                AppendAttribute(sb, comprobante, "MetodoPago")
                AppendAttribute(sb, comprobante, "LugarExpedicion")
            End If

            ' Emisor
            Dim emisor As XmlNode = doc.SelectSingleNode("//cfdi:Emisor", nsMgr)
            If emisor IsNot Nothing Then
                AppendAttribute(sb, emisor, "Rfc")
                AppendAttribute(sb, emisor, "Nombre")
                AppendAttribute(sb, emisor, "RegimenFiscal")
            End If

            ' Receptor
            Dim receptor As XmlNode = doc.SelectSingleNode("//cfdi:Receptor", nsMgr)
            If receptor IsNot Nothing Then
                AppendAttribute(sb, receptor, "Rfc")
                AppendAttribute(sb, receptor, "Nombre")
                AppendAttribute(sb, receptor, "DomicilioFiscalReceptor")
                AppendAttribute(sb, receptor, "RegimenFiscalReceptor")
                AppendAttribute(sb, receptor, "UsoCFDI")
            End If

            sb.Append("|")
            Return sb.ToString()
        End Function

        Private Shared Sub AppendAttribute(sb As StringBuilder, node As XmlNode, attributeName As String)
            Dim attr As XmlAttribute = node.Attributes(attributeName)
            If attr IsNot Nothing AndAlso Not String.IsNullOrEmpty(attr.Value) Then
                sb.Append(attr.Value)
                sb.Append("|")
            End If
        End Sub

        ''' <summary>
        ''' Simula el timbrado con un PAC (punto de integración)
        ''' En producción, aquí se conectaría con el servicio web del PAC
        ''' </summary>
        Public Shared Function TimbrarCFDI(cfdiId As Integer, xmlSellado As String) As Boolean
            ' NOTA: Este es un punto de integración con el PAC
            ' Cada PAC tiene su propia API/Web Service
            ' Ejemplo de datos que retornaría el PAC:

            Try
                ' Simulación de respuesta del PAC
                Dim uuid As String = Guid.NewGuid().ToString().ToUpper()
                Dim fechaTimbrado As DateTime = DateTime.Now
                Dim selloSAT As String = "SELLO_SAT_EJEMPLO_BASE64..."
                Dim noCertificadoSAT As String = "00001000000000000001"
                Dim cadenaOriginal As String = GenerarCadenaOriginal(xmlSellado)

                ' En producción, el xmlTimbrado vendría del PAC con el nodo TimbreFiscalDigital
                Dim xmlTimbrado As String = AgregarTimbreFiscal(xmlSellado, uuid, fechaTimbrado, selloSAT, noCertificadoSAT)

                ' Actualizar registro en BD
                CFDIDAL.ActualizarTimbrado(cfdiId, uuid, fechaTimbrado, "", selloSAT, noCertificadoSAT, cadenaOriginal, xmlTimbrado)

                Return True
            Catch ex As Exception
                ' Registrar error
                Throw New Exception("Error al timbrar CFDI: " & ex.Message)
            End Try
        End Function

        ''' <summary>
        ''' Agrega el nodo TimbreFiscalDigital al XML (simulación)
        ''' </summary>
        Private Shared Function AgregarTimbreFiscal(xml As String, uuid As String, fechaTimbrado As DateTime,
                                                    selloSAT As String, noCertificadoSAT As String) As String
            Dim doc As New XmlDocument()
            doc.LoadXml(xml)

            Dim nsMgr As New XmlNamespaceManager(doc.NameTable)
            nsMgr.AddNamespace("cfdi", NAMESPACE_CFDI)

            ' Crear nodo Complemento si no existe
            Dim comprobante As XmlNode = doc.SelectSingleNode("//cfdi:Comprobante", nsMgr)
            Dim complemento As XmlNode = doc.SelectSingleNode("//cfdi:Complemento", nsMgr)

            If complemento Is Nothing Then
                complemento = doc.CreateElement("cfdi", "Complemento", NAMESPACE_CFDI)
                comprobante.AppendChild(complemento)
            End If

            ' Crear nodo TimbreFiscalDigital
            Dim tfd As XmlElement = doc.CreateElement("tfd", "TimbreFiscalDigital", "http://www.sat.gob.mx/TimbreFiscalDigital")
            tfd.SetAttribute("xmlns:tfd", "http://www.sat.gob.mx/TimbreFiscalDigital")
            tfd.SetAttribute("Version", "1.1")
            tfd.SetAttribute("UUID", uuid)
            tfd.SetAttribute("FechaTimbrado", FormatearFechaCFDI(fechaTimbrado))
            tfd.SetAttribute("SelloSAT", selloSAT)
            tfd.SetAttribute("NoCertificadoSAT", noCertificadoSAT)
            tfd.SetAttribute("SelloCFD", "SELLO_CFD...")

            complemento.AppendChild(tfd)

            Return doc.OuterXml
        End Function

    End Class

    ''' <summary>
    ''' Lógica de negocio para Cobranza
    ''' </summary>
    Public Class CobranzaBLL

        Private Shared _empresaId As Integer = Convert.ToInt32(System.Configuration.ConfigurationManager.AppSettings("EmpresaId"))

        Public Shared Function ObtenerDocumentosPendientes(clienteId As Integer) As DataTable
            Return CobranzaDAL.ObtenerDocumentosPendientes(clienteId)
        End Function

        Public Shared Function RegistrarPago(clienteId As Integer, fecha As DateTime, importe As Decimal,
                                             formaPagoClave As String, metodoPagoClave As String,
                                             referencia As String, observaciones As String, usuario As String) As Integer
            Return CobranzaDAL.Registrar(_empresaId, clienteId, fecha, importe, formaPagoClave,
                                         metodoPagoClave, referencia, observaciones, usuario)
        End Function

        Public Shared Sub AplicarPagoADocumento(cobranzaId As Integer, documentoVentaId As Integer, importeAplicado As Decimal)
            CobranzaDAL.AplicarPago(cobranzaId, documentoVentaId, importeAplicado)
        End Sub

    End Class

End Namespace
