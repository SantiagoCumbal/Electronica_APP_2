// EJEMPLO DE USO: CarritoService

import 'package:flutter_application_1/models/producto.dart';
import 'package:flutter_application_1/services/carrito_service.dart';

// ============================================================
// EJEMPLO 1: Agregar un producto simple
// ============================================================
Future<void> ejemplo1() async {
  // Crear un producto
  final laptop = Producto(
    id: '1',
    nombre: 'Laptop Pro',
    descripcion: 'Laptop de alto rendimiento',
    precio: 1299.99,
    imagenUrl: 'laptop',
    categoria: 'Electrónica',
  );

  // LLAMAR: Agregar al carrito (cantidad por defecto = 1)
  final resultado = await CarritoService.agregarProducto(laptop);

  if (resultado['success']) {
    print('✅ ${resultado['mensaje']}');
  } else {
    print('❌ ${resultado['mensaje']}');
  }
}

// ============================================================
// EJEMPLO 2: Agregar con cantidad personalizada
// ============================================================
Future<void> ejemplo2() async {
  final auriculares = Producto(
    id: '2',
    nombre: 'Auriculares BT',
    descripcion: 'Auriculares inalámbricos',
    precio: 89.99,
    imagenUrl: 'headphones',
    categoria: 'Electrónica',
  );

  // LLAMAR: Agregar 5 unidades
  final resultado = await CarritoService.agregarProducto(
    auriculares,
    cantidad: 5,
  );

  print(resultado);
}

// ============================================================
// EJEMPLO 3: Manejo completo de error/éxito
// ============================================================
Future<void> ejemplo3() async {
  final producto = Producto(
    id: '3',
    nombre: 'Smartwatch',
    descripcion: 'Reloj inteligente deportivo',
    precio: 249.99,
    imagenUrl: 'watch',
    categoria: 'Electrónica',
  );

  try {
    final resultado = await CarritoService.agregarProducto(
      producto,
      cantidad: 2,
    );

    // VERIFICAR: Si fue exitoso
    if (resultado['success'] as bool) {
      final nombreProducto = resultado['productoNombre'] as String;
      final nuevaCantidad = resultado['nuevaCantidad'] as int;
      print('Producto: $nombreProducto, Cantidad: $nuevaCantidad');
    } else {
      // VERIFICAR: Si hubo error
      final mensaje = resultado['mensaje'] as String;
      final codigoError = resultado['codigoError'] as String;
      print('Error ($codigoError): $mensaje');
    }
  } catch (e) {
    print('Error no controlado: $e');
  }
}

// ============================================================
// EJEMPLO 4: Obtener información del carrito
// ============================================================
void ejemplo4() {
  // Obtener todos los items
  final items = CarritoService.obtenerCarrito();
  print('Items en carrito: ${items.length}');

  // Obtener total
  final total = CarritoService.obtenerTotal();
  print('Total: \$${total.toStringAsFixed(2)}');

  // Obtener cantidad de items
  final cantidad = CarritoService.obtenerCantidadItems();
  print('Cantidad de productos distintos: $cantidad');
}

// ============================================================
// EJEMPLO 5: Vaciar carrito
// ============================================================
void ejemplo5() {
  CarritoService.vaciarCarrito();
  print('Carrito vaciado');
}

// ============================================================
// EJEMPLO 6: Simular flujo completo
// ============================================================
Future<void> ejemplo6() async {
  print('\n=== SIMULACIÓN DE FLUJO COMPLETO ===\n');

  // Crear productos
  final laptop = Producto(
    id: '1',
    nombre: 'Laptop',
    descripcion: 'Laptop Pro',
    precio: 1299.99,
    imagenUrl: 'laptop',
    categoria: 'Electrónica',
  );

  final auriculares = Producto(
    id: '2',
    nombre: 'Auriculares',
    descripcion: 'Auriculares Inalámbricos',
    precio: 89.99,
    imagenUrl: 'headphones',
    categoria: 'Electrónica',
  );

  // Paso 1: Agregar laptop (1 unidad)
  print('📝 Agregando Laptop...');
  var resultado = await CarritoService.agregarProducto(laptop, cantidad: 1);
  print('   Resultado: ${resultado['mensaje']}\n');

  // Paso 2: Agregar auriculares (2 unidades)
  print('📝 Agregando Auriculares...');
  resultado = await CarritoService.agregarProducto(auriculares, cantidad: 2);
  print('   Resultado: ${resultado['mensaje']}\n');

  // Paso 3: Intentar agregar laptop nuevamente (debe incrementar)
  print('📝 Agregando más Laptops...');
  resultado = await CarritoService.agregarProducto(laptop, cantidad: 1);
  print('   Resultado: ${resultado['mensaje']}\n');

  // Paso 4: Mostrar resumen
  final items = CarritoService.obtenerCarrito();
  print('📊 RESUMEN DEL CARRITO:');
  for (var item in items) {
    final subtotal = item.obtenerSubtotal();
    print(
      '   - ${item.producto.nombre}: ${item.cantidad}x \$${item.producto.precio} = \$${subtotal.toStringAsFixed(2)}',
    );
  }
  print('   Total: \$${CarritoService.obtenerTotal().toStringAsFixed(2)}\n');
}

// ============================================================
// EJEMPLO 7: Manejo de cantidad inválida
// ============================================================
Future<void> ejemplo7() async {
  final producto = Producto(
    id: '1',
    nombre: 'Test',
    descripcion: 'Test',
    precio: 10.0,
    imagenUrl: 'test',
    categoria: 'Test',
  );

  // INTENTO: Agregar con cantidad 0 (debe fallar)
  print('Intento con cantidad 0:');
  var resultado = await CarritoService.agregarProducto(producto, cantidad: 0);
  print('   ✗ ${resultado['mensaje']}\n');

  // INTENTO: Agregar con cantidad negativa (debe fallar)
  print('Intento con cantidad negativa:');
  resultado = await CarritoService.agregarProducto(producto, cantidad: -5);
  print('   ✗ ${resultado['mensaje']}\n');
}

/*
NOTAS IMPORTANTES:

1. El método agregarProducto() es ASÍNCRONO (Future)
   → Siempre usa 'await' para esperar el resultado

2. El delay de 1-2 segundos es SIMULADO
   → En producción, sería una llamada HTTP real

3. Hay 10% de probabilidad de error simulado
   → Sirve para probar el manejo de errores

4. Si un producto ya existe, se incrementa la cantidad
   → No se agrega duplicado

5. El servicio usa una lista estática
   → Los datos persisten mientras la app esté abierta
   → Se pierden si se cierra la app

6. Para obtener datos del carrito, usa:
   → obtenerCarrito()      // Lista de items
   → obtenerTotal()        // Suma de precios
   → obtenerCantidadItems()// Cantidad de productos distintos

*/
