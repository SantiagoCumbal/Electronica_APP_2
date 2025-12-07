// PRUEBAS UNITARIAS SUGERIDAS PARA CARRITO SERVICE
// Este archivo contiene ejemplos de pruebas que se pueden implementar

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/models/producto.dart';
import 'package:flutter_application_1/models/carrito_item.dart';
import 'package:flutter_application_1/services/carrito_service.dart';

void main() {
  // ============================================================
  // SETUP: Productos de prueba
  // ============================================================
  final laptopPrueba = Producto(
    id: '1',
    nombre: 'Laptop Test',
    descripcion: 'Laptop para pruebas',
    precio: 1000.0,
    imagenUrl: 'laptop',
    categoria: 'Electrónica',
  );

  final auricularesPrueba = Producto(
    id: '2',
    nombre: 'Auriculares Test',
    descripcion: 'Auriculares para pruebas',
    precio: 100.0,
    imagenUrl: 'headphones',
    categoria: 'Electrónica',
  );

  // ============================================================
  // GRUPO DE PRUEBAS: Validación de cantidad
  // ============================================================
  group('CarritoService - Validación de Cantidad', () {
    setUp(() {
      // ANTES DE CADA PRUEBA: Limpiar carrito
      CarritoService.vaciarCarrito();
    });

    test('Debería rechazar cantidad <= 0', () async {
      // ARRANGE: Preparar datos
      final cantidad = 0;

      // ACT: Ejecutar
      final resultado = await CarritoService.agregarProducto(
        laptopPrueba,
        cantidad: cantidad,
      );

      // ASSERT: Verificar
      expect(resultado['success'], false);
      expect(resultado['codigoError'], 'CANTIDAD_INVALIDA');
    });

    test('Debería rechazar cantidad negativa', () async {
      // ARRANGE
      final cantidad = -5;

      // ACT
      final resultado = await CarritoService.agregarProducto(
        laptopPrueba,
        cantidad: cantidad,
      );

      // ASSERT
      expect(resultado['success'], false);
      expect(resultado['codigoError'], 'CANTIDAD_INVALIDA');
    });

    test('Debería aceptar cantidad positiva', () async {
      // ARRANGE
      final cantidad = 1;

      // ACT
      final resultado = await CarritoService.agregarProducto(
        laptopPrueba,
        cantidad: cantidad,
      );

      // ASSERT
      expect(resultado['success'], true);
    });
  });

  // ============================================================
  // GRUPO DE PRUEBAS: Agregar producto nuevo
  // ============================================================
  group('CarritoService - Agregar Producto Nuevo', () {
    setUp(() {
      CarritoService.vaciarCarrito();
    });

    test('Debería agregar producto nuevo al carrito', () async {
      // ARRANGE
      final cantidadInicial = CarritoService.obtenerCantidadItems();

      // ACT
      final resultado = await CarritoService.agregarProducto(
        laptopPrueba,
        cantidad: 1,
      );

      // ASSERT
      expect(resultado['success'], true);
      expect(resultado['mensaje'], contains('agregado'));
      expect(CarritoService.obtenerCantidadItems(), cantidadInicial + 1);
    });

    test('Debería guardar el nombre del producto en resultado', () async {
      // ACT
      final resultado = await CarritoService.agregarProducto(
        laptopPrueba,
        cantidad: 2,
      );

      // ASSERT
      expect(resultado['productoNombre'], 'Laptop Test');
      expect(resultado['nuevaCantidad'], 2);
    });

    test('Debería tomar 1+ segundo (simulación)', () async {
      // ARRANGE
      final inicio = DateTime.now();

      // ACT
      await CarritoService.agregarProducto(laptopPrueba, cantidad: 1);

      final fin = DateTime.now();
      final duracion = fin.difference(inicio).inMilliseconds;

      // ASSERT (permitir 1+ segundos de delay)
      expect(duracion >= 1000, true);
    });
  });

  // ============================================================
  // GRUPO DE PRUEBAS: Agregar producto existente
  // ============================================================
  group('CarritoService - Incrementar Cantidad Existente', () {
    setUp(() async {
      CarritoService.vaciarCarrito();
      // Agregar producto inicial
      await CarritoService.agregarProducto(laptopPrueba, cantidad: 2);
    });

    test('Debería incrementar cantidad si producto existe', () async {
      // ARRANGE
      final cartAntes = CarritoService.obtenerCarrito();
      final cantidadAntes = cartAntes.first.cantidad; // 2

      // ACT
      final resultado = await CarritoService.agregarProducto(
        laptopPrueba,
        cantidad: 3,
      );

      // ASSERT
      expect(resultado['success'], true);
      expect(resultado['mensaje'], contains('Cantidad actualizada'));
      expect(resultado['nuevaCantidad'], cantidadAntes + 3); // 5
    });

    test('Debería mantener 1 solo item en carrito', () async {
      // ACT
      await CarritoService.agregarProducto(laptopPrueba, cantidad: 5);

      // ASSERT
      expect(CarritoService.obtenerCantidadItems(), 1);
    });

    test('Debería sumar correctamente cantidades múltiples', () async {
      // ARRANGE
      // Carrito: [{Laptop, 2}]

      // ACT
      await CarritoService.agregarProducto(laptopPrueba, cantidad: 1);
      // Carrito: [{Laptop, 3}]

      await CarritoService.agregarProducto(laptopPrueba, cantidad: 7);
      // Carrito: [{Laptop, 10}]

      // ASSERT
      final carrito = CarritoService.obtenerCarrito();
      expect(carrito.first.cantidad, 10);
    });
  });

  // ============================================================
  // GRUPO DE PRUEBAS: Múltiples productos
  // ============================================================
  group('CarritoService - Múltiples Productos', () {
    setUp(() {
      CarritoService.vaciarCarrito();
    });

    test('Debería permitir múltiples productos diferentes', () async {
      // ACT
      await CarritoService.agregarProducto(laptopPrueba, cantidad: 1);
      await CarritoService.agregarProducto(auricularesPrueba, cantidad: 2);

      // ASSERT
      final carrito = CarritoService.obtenerCarrito();
      expect(carrito.length, 2);
      expect(carrito[0].producto.id, '1');
      expect(carrito[1].producto.id, '2');
    });

    test('Debería calcular total correctamente', () async {
      // ARRANGE
      // Laptop: 1000 * 1 = 1000
      // Auriculares: 100 * 2 = 200
      // Total esperado: 1200

      // ACT
      await CarritoService.agregarProducto(laptopPrueba, cantidad: 1);
      await CarritoService.agregarProducto(auricularesPrueba, cantidad: 2);

      // ASSERT
      final total = CarritoService.obtenerTotal();
      expect(total, 1200.0);
    });
  });

  // ============================================================
  // GRUPO DE PRUEBAS: Operaciones de carrito
  // ============================================================
  group('CarritoService - Operaciones', () {
    setUp(() {
      CarritoService.vaciarCarrito();
    });

    test('Debería vaciar el carrito correctamente', () async {
      // ARRANGE
      await CarritoService.agregarProducto(laptopPrueba, cantidad: 2);
      await CarritoService.agregarProducto(auricularesPrueba, cantidad: 1);

      expect(CarritoService.obtenerCantidadItems(), 2);

      // ACT
      CarritoService.vaciarCarrito();

      // ASSERT
      expect(CarritoService.obtenerCantidadItems(), 0);
      expect(CarritoService.obtenerTotal(), 0.0);
    });

    test('Debería obtener carrito como copia', () async {
      // ARRANGE
      await CarritoService.agregarProducto(laptopPrueba, cantidad: 1);

      // ACT
      final carrito1 = CarritoService.obtenerCarrito();
      final carrito2 = CarritoService.obtenerCarrito();

      // ASSERT (diferentes instancias)
      expect(identical(carrito1, carrito2), false);
      // Pero mismo contenido
      expect(carrito1[0].producto.id, carrito2[0].producto.id);
    });

    test('Debería calcular subtotal de item', () async {
      // ARRANGE
      await CarritoService.agregarProducto(laptopPrueba, cantidad: 3);

      // ACT
      final carrito = CarritoService.obtenerCarrito();
      final subtotal = carrito[0].obtenerSubtotal();

      // ASSERT
      expect(subtotal, 3000.0); // 1000 * 3
    });
  });

  // ============================================================
  // GRUPO DE PRUEBAS: Valores por defecto
  // ============================================================
  group('CarritoService - Valores por Defecto', () {
    setUp(() {
      CarritoService.vaciarCarrito();
    });

    test('Debería usar cantidad 1 por defecto', () async {
      // ACT
      final resultado = await CarritoService.agregarProducto(
        laptopPrueba,
        // No especificar cantidad
      );

      // ASSERT
      expect(resultado['nuevaCantidad'], 1);
    });
  });

  // ============================================================
  // GRUPO DE PRUEBAS: Manejo de errores
  // ============================================================
  group('CarritoService - Manejo de Errores', () {
    setUp(() {
      CarritoService.vaciarCarrito();
    });

    test('Debería tener código de error definido', () async {
      // ACT
      final resultado = await CarritoService.agregarProducto(
        laptopPrueba,
        cantidad: 0,
      );

      // ASSERT
      expect(resultado.containsKey('codigoError'), true);
      expect(resultado['codigoError'], isNotEmpty);
    });

    test('Debería incluir mensaje de error descriptivo', () async {
      // ACT
      final resultado = await CarritoService.agregarProducto(
        laptopPrueba,
        cantidad: -1,
      );

      // ASSERT
      expect(resultado['mensaje'], isNotEmpty);
      expect(resultado['mensaje'], contains('cantidad'));
    });
  });

  // ============================================================
  // GRUPO DE PRUEBAS: Estructura de respuesta
  // ============================================================
  group('CarritoService - Estructura de Respuesta', () {
    setUp(() {
      CarritoService.vaciarCarrito();
    });

    test('Respuesta exitosa debe tener campos correctos', () async {
      // ACT
      final resultado = await CarritoService.agregarProducto(
        laptopPrueba,
        cantidad: 1,
      );

      // ASSERT
      expect(resultado.containsKey('success'), true);
      expect(resultado.containsKey('mensaje'), true);
      expect(resultado.containsKey('productoNombre'), true);
      expect(resultado.containsKey('nuevaCantidad'), true);
    });

    test('Respuesta de error debe tener campos correctos', () async {
      // ACT
      final resultado = await CarritoService.agregarProducto(
        laptopPrueba,
        cantidad: 0,
      );

      // ASSERT
      expect(resultado.containsKey('success'), true);
      expect(resultado.containsKey('mensaje'), true);
      expect(resultado.containsKey('codigoError'), true);
    });
  });

  // ============================================================
  // GRUPO DE PRUEBAS: Rendimiento
  // ============================================================
  group('CarritoService - Rendimiento', () {
    setUp(() {
      CarritoService.vaciarCarrito();
    });

    test('Debería manejar múltiples productos sin problemas', () async {
      // ARRANGE
      final productos = [
        for (int i = 0; i < 100; i++)
          Producto(
            id: i.toString(),
            nombre: 'Producto $i',
            descripcion: 'Descripción $i',
            precio: 10.0 + i,
            imagenUrl: 'img$i',
            categoria: 'Categoría',
          ),
      ];

      // ACT & ASSERT
      for (var producto in productos) {
        final resultado = await CarritoService.agregarProducto(
          producto,
          cantidad: 1,
        );
        expect(resultado['success'], true);
      }

      expect(CarritoService.obtenerCantidadItems(), 100);
    });
  });
}

/*
CÓMO EJECUTAR ESTAS PRUEBAS:

1. Asegúrate de que el proyecto tenga las dependencias necesarias:
   
   dev_dependencies:
     flutter_test:
       sdk: flutter

2. Desde la línea de comandos:
   
   flutter test test/services/carrito_service_test.dart

3. O ejecutar todas las pruebas:
   
   flutter test

NOTAS:

- Cada test() es una prueba individual
- setUp() se ejecuta ANTES de cada prueba
- expect() verifica que el resultado sea lo esperado
- El patrón es: ARRANGE → ACT → ASSERT

EJEMPLOS DE VALIDACIÓN:

- expect(valor, true)              → Verificar verdadero
- expect(valor, false)             → Verificar falso
- expect(valor, 'string')          → Verificar igualdad
- expect(lista.length, 3)          → Verificar cantidad
- expect(valor >= 1000, true)      → Verificar condición
- expect(mapa.containsKey('key'), true)  → Verificar clave
- expect(texto, contains('palabra')) → Verificar contenido
*/
