-- =====================================================================
-- DATOS INICIALES - CATÁLOGOS SAT
-- =====================================================================

USE VENTAS
GO

-- =====================================================================
-- RÉGIMEN FISCAL
-- =====================================================================
INSERT INTO Sat_RegimenFiscal (Clave, Descripcion, Fisica, Moral) VALUES
('601', 'General de Ley Personas Morales', 0, 1),
('603', 'Personas Morales con Fines no Lucrativos', 0, 1),
('605', 'Sueldos y Salarios e Ingresos Asimilados a Salarios', 1, 0),
('606', 'Arrendamiento', 1, 0),
('607', 'Régimen de Enajenación o Adquisición de Bienes', 1, 0),
('608', 'Demás ingresos', 1, 0),
('609', 'Consolidación', 0, 1),
('610', 'Residentes en el Extranjero sin Establecimiento Permanente en México', 1, 1),
('611', 'Ingresos por Dividendos (socios y accionistas)', 1, 0),
('612', 'Personas Físicas con Actividades Empresariales y Profesionales', 1, 0),
('614', 'Ingresos por intereses', 1, 0),
('615', 'Régimen de los ingresos por obtención de premios', 1, 0),
('616', 'Sin obligaciones fiscales', 1, 0),
('620', 'Sociedades Cooperativas de Producción que optan por diferir sus ingresos', 0, 1),
('621', 'Incorporación Fiscal', 1, 0),
('622', 'Actividades Agrícolas, Ganaderas, Silvícolas y Pesqueras', 1, 1),
('623', 'Opcional para Grupos de Sociedades', 0, 1),
('624', 'Coordinados', 0, 1),
('625', 'Régimen de las Actividades Empresariales con ingresos a través de Plataformas Tecnológicas', 1, 0),
('626', 'Régimen Simplificado de Confianza', 1, 1)
GO

-- =====================================================================
-- USO CFDI
-- =====================================================================
INSERT INTO Sat_UsoCFDI (Clave, Descripcion, Fisica, Moral) VALUES
('G01', 'Adquisición de mercancías', 1, 1),
('G02', 'Devoluciones, descuentos o bonificaciones', 1, 1),
('G03', 'Gastos en general', 1, 1),
('I01', 'Construcciones', 1, 1),
('I02', 'Mobilario y equipo de oficina por inversiones', 1, 1),
('I03', 'Equipo de transporte', 1, 1),
('I04', 'Equipo de computo y accesorios', 1, 1),
('I05', 'Dados, troqueles, moldes, matrices y herramental', 1, 1),
('I06', 'Comunicaciones telefónicas', 1, 1),
('I07', 'Comunicaciones satelitales', 1, 1),
('I08', 'Otra maquinaria y equipo', 1, 1),
('D01', 'Honorarios médicos, dentales y gastos hospitalarios', 1, 0),
('D02', 'Gastos médicos por incapacidad o discapacidad', 1, 0),
('D03', 'Gastos funerales', 1, 0),
('D04', 'Donativos', 1, 0),
('D05', 'Intereses reales efectivamente pagados por créditos hipotecarios (casa habitación)', 1, 0),
('D06', 'Aportaciones voluntarias al SAR', 1, 0),
('D07', 'Primas por seguros de gastos médicos', 1, 0),
('D08', 'Gastos de transportación escolar obligatoria', 1, 0),
('D09', 'Depósitos en cuentas para el ahorro, primas que tengan como base planes de pensiones', 1, 0),
('D10', 'Pagos por servicios educativos (colegiaturas)', 1, 0),
('P01', 'Por definir', 1, 1),
('S01', 'Sin efectos fiscales', 1, 1),
('CP01', 'Pagos', 1, 1),
('CN01', 'Nómina', 1, 0)
GO

-- =====================================================================
-- FORMA DE PAGO
-- =====================================================================
INSERT INTO Sat_FormaPago (Clave, Descripcion) VALUES
('01', 'Efectivo'),
('02', 'Cheque nominativo'),
('03', 'Transferencia electrónica de fondos'),
('04', 'Tarjeta de crédito'),
('05', 'Monedero electrónico'),
('06', 'Dinero electrónico'),
('08', 'Vales de despensa'),
('12', 'Dación en pago'),
('13', 'Pago por subrogación'),
('14', 'Pago por consignación'),
('15', 'Condonación'),
('17', 'Compensación'),
('23', 'Novación'),
('24', 'Confusión'),
('25', 'Remisión de deuda'),
('26', 'Prescripción o caducidad'),
('27', 'A satisfacción del acreedor'),
('28', 'Tarjeta de débito'),
('29', 'Tarjeta de servicios'),
('30', 'Aplicación de anticipos'),
('31', 'Intermediario pagos'),
('99', 'Por definir')
GO

-- =====================================================================
-- MÉTODO DE PAGO
-- =====================================================================
INSERT INTO Sat_MetodoPago (Clave, Descripcion) VALUES
('PUE', 'Pago en una sola exhibición'),
('PPD', 'Pago en parcialidades o diferido')
GO

-- =====================================================================
-- MONEDA
-- =====================================================================
INSERT INTO Sat_Moneda (Clave, Descripcion, Decimales) VALUES
('MXN', 'Peso Mexicano', 2),
('USD', 'Dólar Americano', 2),
('EUR', 'Euro', 2),
('GBP', 'Libra Esterlina', 2),
('CAD', 'Dólar Canadiense', 2),
('JPY', 'Yen Japonés', 0),
('XXX', 'Los códigos asignados para las transacciones en que intervenga ninguna moneda', 0)
GO

-- =====================================================================
-- CLAVE UNIDAD SAT (Muestra de las más comunes)
-- =====================================================================
INSERT INTO Sat_ClaveUnidad (Clave, Nombre, Descripcion) VALUES
('H87', 'Pieza', 'Unidad de conteo que define el número de piezas'),
('EA', 'Elemento', 'Unidad de conteo que define el número de elementos'),
('E48', 'Unidad de servicio', 'Unidad de conteo para servicios'),
('ACT', 'Actividad', 'Unidad de medida estándar para una actividad'),
('KGM', 'Kilogramo', 'Unidad de masa'),
('LTR', 'Litro', 'Unidad de volumen'),
('MTR', 'Metro', 'Unidad de longitud'),
('MTK', 'Metro cuadrado', 'Unidad de área'),
('MTQ', 'Metro cúbico', 'Unidad de volumen'),
('GRM', 'Gramo', 'Unidad de masa'),
('XBX', 'Caja', 'Unidad de empaque tipo caja'),
('XPK', 'Paquete', 'Unidad de empaque tipo paquete'),
('XKI', 'Kit', 'Conjunto de elementos'),
('SET', 'Conjunto', 'Unidad para conjuntos'),
('PR', 'Par', 'Unidad de conteo de pares'),
('DZN', 'Docena', 'Doce unidades'),
('XUN', 'Unidad', 'Unidad'),
('HUR', 'Hora', 'Unidad de tiempo'),
('DAY', 'Día', 'Unidad de tiempo'),
('MON', 'Mes', 'Unidad de tiempo'),
('ANN', 'Año', 'Unidad de tiempo')
GO

-- =====================================================================
-- CLAVE PRODUCTO/SERVICIO SAT (Muestra de las más comunes)
-- =====================================================================
INSERT INTO Sat_ClaveProdServ (Clave, Descripcion) VALUES
('01010101', 'No existe en el catálogo'),
('10101500', 'Animales vivos de granja'),
('10101501', 'Gatos'),
('10101502', 'Perros'),
('10151500', 'Semillas y bulbos y plántulas'),
('20111500', 'Compuestos y mezclas de aleaciones'),
('25101500', 'Vehículos de motor'),
('31162800', 'Sujetadores'),
('32101600', 'Papel de escritura'),
('41111500', 'Software de sistemas operativos'),
('41111600', 'Software de administración de sistemas'),
('42142900', 'Instrumental quirúrgico'),
('43211500', 'Computadoras'),
('43211503', 'Computadoras portátiles'),
('43211507', 'Computadoras de escritorio'),
('43211508', 'Tabletas'),
('43211509', 'Computadoras'),
('43212100', 'Impresoras'),
('43212104', 'Impresoras láser'),
('43212105', 'Impresoras de inyección'),
('44101700', 'Material de empaque'),
('44121600', 'Papel para impresión y escritura'),
('44121700', 'Carpetas y accesorios'),
('44121800', 'Instrumentos para escribir'),
('44122000', 'Engrapado y perforado'),
('45111600', 'Audiovisuales'),
('45111700', 'Equipos de sonido'),
('46181500', 'Equipos de seguridad personal'),
('47131700', 'Utensilios de limpieza'),
('50101500', 'Productos de panadería'),
('50112000', 'Bebidas'),
('50131600', 'Chocolate'),
('50181900', 'Productos alimenticios preparados'),
('50192100', 'Frutas procesadas'),
('52141500', 'Mobiliario de oficina'),
('52151700', 'Electrodomésticos'),
('53101600', 'Ropa para hombre'),
('53101800', 'Ropa para mujer'),
('53102500', 'Ropa deportiva'),
('53111600', 'Calzado'),
('56101500', 'Muebles de oficina'),
('60101700', 'Libros impresos'),
('60105200', 'Revistas'),
('60121000', 'Materiales de capacitación'),
('72151500', 'Servicios de instalación y mantenimiento de equipos'),
('78101800', 'Transporte de carga por carretera'),
('78102200', 'Servicios de mensajería y paquetería'),
('80101500', 'Servicios de consultoría de negocios'),
('80101600', 'Servicios de asesoramiento'),
('80111500', 'Desarrollo de recursos humanos'),
('80141600', 'Servicios de investigación de mercados'),
('81101500', 'Ingeniería civil'),
('81111500', 'Ingeniería de software'),
('81111800', 'Servicios de sistemas y administración'),
('81112100', 'Servicios de datos'),
('81112200', 'Servicios de internet'),
('82101500', 'Servicios de publicidad'),
('82111800', 'Escritura y traducciones'),
('84111500', 'Servicios de contabilidad'),
('84111600', 'Servicios de auditoría'),
('84121500', 'Servicios bancarios'),
('84131500', 'Servicios de seguros de vida'),
('85101500', 'Administración de atención médica'),
('85121800', 'Servicios médicos especializados'),
('86101700', 'Capacitación vocacional no científica'),
('90101500', 'Restaurantes y catering'),
('90111600', 'Servicios de hoteles'),
('92121700', 'Servicios de mantenimiento de instalaciones'),
('93141500', 'Servicios de organizaciones políticas'),
('94101500', 'Organizaciones religiosas'),
('95101500', 'Tierras y edificios privados')
GO

PRINT 'Catálogos SAT insertados exitosamente'
GO
