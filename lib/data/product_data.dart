import '../models/product.dart';

/// Fuente de datos en memoria del inventario (42 productos, 4 categorías).
///
/// El informe no contiene ningún dato fijo: todo lo que aparece en el PDF
/// sale de esta lista a través del filtro y del resumen.
// Una fila por producto para que la tabla de datos se lea como una hoja.
// dart format off
const List<Product> inventoryProducts = [
  // Portátiles
  Product(code: 'POR-001', name: 'Portátil Lenovo IdeaPad 5 14"', category: 'Portátiles', stock: 12, unitPrice: 649.00, minStock: 5),
  Product(code: 'POR-002', name: 'Portátil HP Pavilion 15', category: 'Portátiles', stock: 3, unitPrice: 579.90, minStock: 5),
  Product(code: 'POR-003', name: 'Portátil ASUS Vivobook 16', category: 'Portátiles', stock: 8, unitPrice: 529.00, minStock: 4),
  Product(code: 'POR-004', name: 'Portátil Acer Aspire 3', category: 'Portátiles', stock: 15, unitPrice: 399.99, minStock: 6),
  Product(code: 'POR-005', name: 'Portátil Dell Latitude 5440', category: 'Portátiles', stock: 2, unitPrice: 1049.00, minStock: 3),
  Product(code: 'POR-006', name: 'MacBook Air 13" M3', category: 'Portátiles', stock: 4, unitPrice: 1199.00, minStock: 2),
  Product(code: 'POR-007', name: 'Portátil MSI Thin GF63 gaming', category: 'Portátiles', stock: 6, unitPrice: 849.00, minStock: 3),
  Product(code: 'POR-008', name: 'Chromebook Lenovo IdeaPad Slim 3', category: 'Portátiles', stock: 1, unitPrice: 299.00, minStock: 4),
  Product(code: 'POR-009', name: 'Portátil Microsoft Surface Laptop 7', category: 'Portátiles', stock: 3, unitPrice: 1299.00, minStock: 2),
  Product(code: 'POR-010', name: 'Portátil Huawei MateBook D 16', category: 'Portátiles', stock: 7, unitPrice: 699.00, minStock: 3),
  // Periféricos
  Product(code: 'PER-001', name: 'Ratón Logitech MX Master 3S', category: 'Periféricos', stock: 25, unitPrice: 99.99, minStock: 10),
  Product(code: 'PER-002', name: 'Teclado mecánico Keychron K2 (ñ)', category: 'Periféricos', stock: 4, unitPrice: 89.00, minStock: 8),
  Product(code: 'PER-003', name: 'Monitor LG UltraGear 27" QHD', category: 'Periféricos', stock: 9, unitPrice: 279.00, minStock: 4),
  Product(code: 'PER-004', name: 'Monitor Samsung Odyssey G5 32"', category: 'Periféricos', stock: 5, unitPrice: 329.00, minStock: 3),
  Product(code: 'PER-005', name: 'Webcam Logitech C920 HD Pro', category: 'Periféricos', stock: 14, unitPrice: 69.90, minStock: 6),
  Product(code: 'PER-006', name: 'Auriculares HyperX Cloud II', category: 'Periféricos', stock: 3, unitPrice: 79.00, minStock: 6),
  Product(code: 'PER-007', name: 'Impresora multifunción HP DeskJet 2820e', category: 'Periféricos', stock: 11, unitPrice: 59.99, minStock: 4),
  Product(code: 'PER-008', name: 'Alfombrilla XXL SteelSeries QcK', category: 'Periféricos', stock: 40, unitPrice: 24.99, minStock: 15),
  Product(code: 'PER-009', name: 'Altavoces Creative Pebble 2.0', category: 'Periféricos', stock: 18, unitPrice: 26.50, minStock: 8),
  Product(code: 'PER-010', name: 'Hub USB-C Anker 7 en 1', category: 'Periféricos', stock: 6, unitPrice: 39.99, minStock: 10),
  Product(code: 'PER-011', name: 'Tableta gráfica Wacom One S', category: 'Periféricos', stock: 7, unitPrice: 64.00, minStock: 3),
  // Componentes
  Product(code: 'COM-001', name: 'Procesador AMD Ryzen 7 7800X3D', category: 'Componentes', stock: 6, unitPrice: 389.00, minStock: 3),
  Product(code: 'COM-002', name: 'Procesador Intel Core i5-14600K', category: 'Componentes', stock: 2, unitPrice: 299.00, minStock: 3),
  Product(code: 'COM-003', name: 'Tarjeta gráfica NVIDIA RTX 4070 Super', category: 'Componentes', stock: 3, unitPrice: 619.00, minStock: 2),
  Product(code: 'COM-004', name: 'Tarjeta gráfica AMD Radeon RX 7800 XT', category: 'Componentes', stock: 1, unitPrice: 529.00, minStock: 2),
  Product(code: 'COM-005', name: 'Memoria Corsair Vengeance 32 GB DDR5', category: 'Componentes', stock: 20, unitPrice: 109.90, minStock: 8),
  Product(code: 'COM-006', name: 'Placa base ASUS TUF B650-Plus', category: 'Componentes', stock: 5, unitPrice: 189.00, minStock: 3),
  Product(code: 'COM-007', name: 'Fuente Corsair RM850e 80+ Gold', category: 'Componentes', stock: 9, unitPrice: 124.90, minStock: 4),
  Product(code: 'COM-008', name: 'Caja Fractal Design North', category: 'Componentes', stock: 4, unitPrice: 139.00, minStock: 2),
  Product(code: 'COM-009', name: 'Disipador Noctua NH-D15', category: 'Componentes', stock: 2, unitPrice: 109.00, minStock: 3),
  Product(code: 'COM-010', name: 'Pasta térmica Arctic MX-6 (4 g)', category: 'Componentes', stock: 35, unitPrice: 7.99, minStock: 20),
  Product(code: 'COM-011', name: 'Ventilador be quiet! Pure Wings 3 120 mm', category: 'Componentes', stock: 12, unitPrice: 12.90, minStock: 15),
  // Almacenamiento
  Product(code: 'ALM-001', name: 'SSD Samsung 990 EVO Plus 1 TB', category: 'Almacenamiento', stock: 22, unitPrice: 84.90, minStock: 10),
  Product(code: 'ALM-002', name: 'SSD Crucial P3 Plus 2 TB', category: 'Almacenamiento', stock: 7, unitPrice: 119.00, minStock: 8),
  Product(code: 'ALM-003', name: 'SSD WD Black SN850X 2 TB', category: 'Almacenamiento', stock: 5, unitPrice: 159.00, minStock: 4),
  Product(code: 'ALM-004', name: 'Disco duro Seagate BarraCuda 4 TB', category: 'Almacenamiento', stock: 10, unitPrice: 89.99, minStock: 5),
  Product(code: 'ALM-005', name: 'Disco externo WD Elements 5 TB', category: 'Almacenamiento', stock: 3, unitPrice: 129.00, minStock: 4),
  Product(code: 'ALM-006', name: 'Memoria USB SanDisk Ultra 128 GB', category: 'Almacenamiento', stock: 60, unitPrice: 11.99, minStock: 25),
  Product(code: 'ALM-007', name: 'Tarjeta microSD Samsung EVO 256 GB', category: 'Almacenamiento', stock: 30, unitPrice: 22.49, minStock: 15),
  Product(code: 'ALM-008', name: 'NAS Synology DS224+', category: 'Almacenamiento', stock: 2, unitPrice: 339.00, minStock: 2),
  Product(code: 'ALM-009', name: 'SSD externo Samsung T7 1 TB', category: 'Almacenamiento', stock: 8, unitPrice: 99.00, minStock: 6),
  Product(code: 'ALM-010', name: 'Disco duro WD Red Plus 8 TB', category: 'Almacenamiento', stock: 4, unitPrice: 209.00, minStock: 3),
];
// dart format on

/// Categorías disponibles, en el orden en que aparecen en los datos.
List<String> get inventoryCategories =>
    inventoryProducts.map((p) => p.category).toSet().toList();
