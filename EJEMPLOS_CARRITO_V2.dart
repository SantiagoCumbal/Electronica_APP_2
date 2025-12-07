// EJEMPLOS DE USO - NUEVAS FUNCIONALIDADES V2.0
// Demuestra cómo usar todas las nuevas funciones del CarritoService

import 'package:flutter_application_1/models/producto.dart';
import 'package:flutter_application_1/services/carrito_service.dart';

// ============================================================
// EJEMPLO 1: Eliminar un producto del carrito
// ============================================================
Future<void> ejemplo1_eliminarProducto() async {
  print('\n=== EJEMPLO 1: Eliminar Producto ===\n');

  // Primero, agregar un producto
  await CarritoService.agregarProducto(
    Producto(
      id: '1',
      nombre: 'Laptop',
      descripcion: 'Laptop Pro',
      precio: 1000.0,
      imagenUrl: 'laptop',
      categoria: 'Electrónica',
    ),
    cantidad: 1,
  );
  print('✓ Laptop agregada');

  // Ahora eliminarla
  final resultado = await CarritoService.eliminarProducto('1');

  if (resultado['success']) {
    print('✓ ${resultado['mensaje']}');
    // Resultado: "Laptop eliminado del carrito"
  } else {
    print('✗ ${resultado['mensaje']}');
    // Si hay error: "Stock insuficiente", "Error de conexión", etc.
  }

  print('Carrito después: ${CarritoService.obtenerCantidadItems()} items\n');
}

// ============================================================
// EJEMPLO 2: Actualizar cantidad de un producto
// ============================================================
Future<void> ejemplo2_actualizarCantidad() async {
  print('=== EJEMPLO 2: Actualizar Cantidad ===\n');

  final laptop = Producto(
    id: '2',
    nombre: 'Laptop Gaming',
    descripcion: 'Para juegos',
    precio: 2000.0,
    imagenUrl: 'laptop',
    categoria: 'Electrónica',
  );

  // Agregar con cantidad 2
  await CarritoService.agregarProducto(laptop, cantidad: 2);
  print('✓ Laptop agregada con cantidad 2');

  // Actualizar a cantidad 5
  final resultado = await CarritoService.actualizarCantidad(laptop.id, 5);

  if (resultado['success']) {
    print('✓ ${resultado['mensaje']}');
    // Resultado: "Cantidad actualizada de 2 a 5"
    print('  Anterior: ${resultado['cantidadAnterior']}');
    print('  Nueva: ${resultado['nuevaCantidad']}\n');
  }
}

// ============================================================
// EJEMPLO 3: Validar cantidad máxima (stock)
// ============================================================
Future<void> ejemplo3_validarStock() async {
  print('=== EJEMPLO 3: Validar Stock (Máximo 10) ===\n');

  final producto = Producto(
    id: '3',
    nombre: 'Auriculares',
    descripcion: 'Inalámbricos',
    precio: 100.0,
    imagenUrl: 'headphones',
    categoria: 'Electrónica',
  );

  // Intento 1: Agregar cantidad válida (8)
  var resultado = await CarritoService.agregarProducto(producto, cantidad: 8);
  print('Intento agregar 8: ${resultado['success']} ✓');

  // Intento 2: Agregar cantidad que excede stock (3 más = 11 total)
  resultado = await CarritoService.agregarProducto(producto, cantidad: 3);
  if (!resultado['success']) {
    print('Intento agregar 3 más:');
    print('✗ ${resultado['mensaje']}');
    // Resultado: "Stock insuficiente. Máximo: 10 unidades"
  }

  // Intento 3: Actualizar a cantidad excesiva
  resultado = await CarritoService.actualizarCantidad(producto.id, 15);
  if (!resultado['success']) {
    print('Intento actualizar a 15:');
    print('✗ ${resultado['mensaje']}\n');
    // Resultado: "Stock insuficiente. Máximo: 10 unidades"
  }
}

// ============================================================
// EJEMPLO 4: Obtener todos los items del carrito
// ============================================================
void ejemplo4_obtenerCarrito() {
  print('=== EJEMPLO 4: Obtener Items del Carrito ===\n');

  final items = CarritoService.obtenerCarrito();

  print('Total de productos distintos: ${items.length}');

  for (var item in items) {
    print('\nProducto: ${item.producto.nombre}');
    print('  Cantidad: ${item.cantidad}');
    print('  Precio unitario: \$${item.producto.precio.toStringAsFixed(2)}');
    print('  Subtotal: \$${item.obtenerSubtotal().toStringAsFixed(2)}');
  }
  print('\n');
}

// ============================================================
// EJEMPLO 5: Vaciar carrito completo
// ============================================================
Future<void> ejemplo5_vaciarCarrito() async {
  print('=== EJEMPLO 5: Vaciar Carrito ===\n');

  // Verificar que hay items
  final cantidadAntes = CarritoService.obtenerCantidadItems();
  print('Items antes: $cantidadAntes');

  // Vaciar
  final resultado = await CarritoService.vaciarCarrito();

  if (resultado['success']) {
    print('✓ ${resultado['mensaje']}');
    // Resultado: "Carrito vaciado (3 productos removidos)"
    print('Productos removidos: ${resultado['productosRemovidos']}');
  } else {
    print('✗ ${resultado['mensaje']}');
    // Si carrito está vacío: "El carrito ya está vacío"
  }

  // Verificar después
  final cantidadDespues = CarritoService.obtenerCantidadItems();
  print('Items después: $cantidadDespues\n');
}

// ============================================================
// EJEMPLO 6: Calcular totales (Subtotal, Descuento, Impuestos)
// ============================================================
void ejemplo6_calcularTotales() {
  print('=== EJEMPLO 6: Calcular Totales ===\n');

  // Agregar productos de prueba
  final productos = [
    ('1', 'Laptop', 1000.0, 2), // 2 × 1000 = 2000
    ('2', 'Auriculares', 100.0, 1), // 1 × 100 = 100
    ('3', 'Mouse', 50.0, 1), // 1 × 50 = 50
  ];

  // Simular carrito con estos productos
  final totales = CarritoService.calcularTotales();

  print('DESGLOSE DE PRECIOS:');
  print('─' * 40);
  print('Subtotal:  \$${totales['subtotal']!.toStringAsFixed(2)}');

  if (totales['descuento']! > 0) {
    print('Descuento: -\$${totales['descuento']!.toStringAsFixed(2)} (10%)');
  } else {
    print('Descuento: \$0.00 (No aplica)');
  }

  print('Impuestos: +\$${totales['impuestos']!.toStringAsFixed(2)} (12%)');
  print('─' * 40);
  print('Total:     \$${totales['total']!.toStringAsFixed(2)}\n');

  // Explicación
  print('EXPLICACIÓN:');
  print('• Subtotal = Suma de (precio × cantidad)');
  print('• Descuento = 10% si Subtotal > \$100, sino 0%');
  print('• Impuestos = 12% sobre el Subtotal');
  print('• Total = Subtotal - Descuento + Impuestos\n');
}

// ============================================================
// EJEMPLO 7: Manejo de errores aleatorios (20% probabilidad)
// ============================================================
Future<void> ejemplo7_manejarErrores() async {
  print('=== EJEMPLO 7: Manejo de Errores (20% Probabilidad) ===\n');

  final producto = Producto(
    id: '4',
    nombre: 'Producto Test',
    descripcion: 'Para pruebas',
    precio: 100.0,
    imagenUrl: 'test',
    categoria: 'Test',
  );

  // Intentar varias veces (para ver los errores)
  for (int i = 0; i < 5; i++) {
    print('Intento $i:');

    final resultado = await CarritoService.agregarProducto(
      producto,
      cantidad: 1,
    );

    if (resultado['success']) {
      print('  ✓ Éxito: ${resultado['mensaje']}');
    } else {
      print('  ✗ Error: ${resultado['mensaje']}');
      print('    Código: ${resultado['codigoError']}');
    }
  }

  print('\nPosibles errores simulados (20% chance):');
  print('• STOCK_INSUFICIENTE');
  print('• ERROR_CONEXION');
  print('• PRODUCTO_NO_DISPONIBLE');
  print('• SESION_EXPIRADA\n');
}

// ============================================================
// EJEMPLO 8: Flujo completo de compra
// ============================================================
Future<void> ejemplo8_flujoCompleto() async {
  print('\n=== EJEMPLO 8: Flujo Completo de Compra ===\n');

  // Limpiar carrito
  if (CarritoService.obtenerCantidadItems() > 0) {
    await CarritoService.vaciarCarrito();
  }

  final laptop = Producto(
    id: '1',
    nombre: 'Laptop Pro',
    descripcion: 'Laptop profesional',
    precio: 1500.0,
    imagenUrl: 'laptop',
    categoria: 'Electrónica',
  );

  final auriculares = Producto(
    id: '2',
    nombre: 'Auriculares Premium',
    descripcion: 'Auriculares de alta calidad',
    precio: 200.0,
    imagenUrl: 'headphones',
    categoria: 'Electrónica',
  );

  // PASO 1: Agregar laptop
  print('PASO 1: Agregar Laptop');
  var resultado = await CarritoService.agregarProducto(laptop, cantidad: 1);
  print('✓ ${resultado['mensaje']}\n');

  // PASO 2: Agregar auriculares
  print('PASO 2: Agregar Auriculares');
  resultado = await CarritoService.agregarProducto(auriculares, cantidad: 2);
  print('✓ ${resultado['mensaje']}\n');

  // PASO 3: Ver carrito
  print('PASO 3: Ver Carrito');
  final items = CarritoService.obtenerCarrito();
  for (var item in items) {
    print('• ${item.producto.nombre} x${item.cantidad}');
  }
  print('Total items: ${items.length}\n');

  // PASO 4: Cambiar cantidad de auriculares
  print('PASO 4: Cambiar cantidad de auriculares a 3');
  resultado = await CarritoService.actualizarCantidad(auriculares.id, 3);
  print('✓ ${resultado['mensaje']}\n');

  // PASO 5: Ver totales
  print('PASO 5: Ver Totales');
  final totales = CarritoService.calcularTotales();
  print('Subtotal: \$${totales['subtotal']!.toStringAsFixed(2)}');
  print('Descuento: \$${totales['descuento']!.toStringAsFixed(2)}');
  print('Impuestos: \$${totales['impuestos']!.toStringAsFixed(2)}');
  print('Total: \$${totales['total']!.toStringAsFixed(2)}\n');

  // PASO 6: Eliminar un producto
  print('PASO 6: Eliminar auriculares');
  resultado = await CarritoService.eliminarProducto(auriculares.id);
  print('✓ ${resultado['mensaje']}\n');

  // PASO 7: Ver carrito final
  print('PASO 7: Carrito Final');
  final itemsFinal = CarritoService.obtenerCarrito();
  print('Productos: ${itemsFinal.length}');
  for (var item in itemsFinal) {
    print('• ${item.producto.nombre} x${item.cantidad}');
  }

  // PASO 8: Calcular total final
  print('\nPASO 8: Total Final');
  final totalesFinal = CarritoService.calcularTotales();
  print('Total: \$${totalesFinal['total']!.toStringAsFixed(2)}');

  // PASO 9: Vaciar carrito
  print('\nPASO 9: Vaciar Carrito');
  resultado = await CarritoService.vaciarCarrito();
  print('✓ ${resultado['mensaje']}\n');
}

// ============================================================
// FUNCIÓN MAIN: Ejecutar ejemplos
// ============================================================
void main() async {
  print('\n' + '=' * 50);
  print('EJEMPLOS - CARRITO SERVICE V2.0');
  print('=' * 50);

  // Descomentar el ejemplo que quieras ejecutar:

  // await ejemplo1_eliminarProducto();
  // await ejemplo2_actualizarCantidad();
  // await ejemplo3_validarStock();
  // ejemplo4_obtenerCarrito();
  // await ejemplo5_vaciarCarrito();
  // ejemplo6_calcularTotales();
  // await ejemplo7_manejarErrores();
  await ejemplo8_flujoCompleto();

  print('=' * 50);
  print('FIN DE EJEMPLOS');
  print('=' * 50 + '\n');
}

/*
NOTAS IMPORTANTES:

1. ASYNC/AWAIT:
   • Funciones con "await" devuelven Future
   • Funciones sin "await" son síncronas

2. ERRORES (20% probabilidad):
   • "Stock insuficiente"
   • "Error de conexión"
   • "Producto no disponible"
   • "Sesión expirada"

3. VALIDACIONES:
   • Cantidad: >= 1
   • Stock máximo: 10 unidades por producto
   • Producto debe existir en carrito (para eliminar/actualizar)

4. CÁLCULOS:
   • Subtotal = Σ(precio × cantidad)
   • Descuento = 10% si Subtotal > $100
   • Impuestos = 12% del Subtotal
   • Total = Subtotal - Descuento + Impuestos

5. MANEJO DE ERRORES:
   • Siempre verificar resultado['success']
   • Si error: No se modifica el carrito
   • Permitir reintentar al usuario

*/
