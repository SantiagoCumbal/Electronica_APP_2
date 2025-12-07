# 🚀 INICIO RÁPIDO - CARRITO V2.0

**Versión:** 2.0  
**Estado:** ✅ Completo  
**Fecha:** Diciembre 6, 2025

---

## ⚡ 1 MINUTO: ¿QUÉ SE AGREGÓ?

✨ **6 operaciones de carrito completamente funcionales:**

1. ✅ **Agregar** producto (mejorado)
2. ✅ **Eliminar** producto
3. ✅ **Actualizar** cantidad
4. ✅ **Obtener** items
5. ✅ **Vaciar** carrito
6. ✅ **Calcular** totales (con descuento e impuestos)

**Más:** Simulación de 20 errores aleatorios, stock máximo de 10, y delay 1-2 segundos en toda operación.

---

## 🎯 5 MINUTOS: USAR EN CÓDIGO

### Agregar producto
```dart
final resultado = await CarritoService.agregarProducto(producto, cantidad: 2);
if (resultado['success']) {
  print('✓ ${resultado['mensaje']}');
} else {
  print('✗ Error: ${resultado['mensaje']}');
}
```

### Eliminar producto
```dart
final resultado = await CarritoService.eliminarProducto('id-producto');
if (resultado['success']) {
  print('✓ Eliminado');
}
```

### Actualizar cantidad
```dart
final resultado = await CarritoService.actualizarCantidad('id-producto', 5);
if (resultado['success']) {
  print('✓ Cantidad: ${resultado['nuevaCantidad']}');
}
```

### Ver carrito
```dart
final items = CarritoService.obtenerCarrito();
for (var item in items) {
  print('${item.producto.nombre} × ${item.cantidad}');
}
```

### Ver totales
```dart
final totales = CarritoService.calcularTotales();
print('Subtotal: \$${totales['subtotal']!.toStringAsFixed(2)}');
print('Descuento: \$${totales['descuento']!.toStringAsFixed(2)}');
print('Impuestos: \$${totales['impuestos']!.toStringAsFixed(2)}');
print('Total: \$${totales['total']!.toStringAsFixed(2)}');
```

### Vaciar carrito
```dart
final resultado = await CarritoService.vaciarCarrito();
if (resultado['success']) {
  print('✓ Carrito vaciado');
}
```

---

## 📊 CARACTERÍSTICAS CLAVE

| Característica | Detalles |
|---|---|
| **Stock máximo** | 10 unidades por producto |
| **Cantidad mínima** | 1 unidad |
| **Descuento** | 10% si subtotal > $100 |
| **Impuestos** | 12% sobre el subtotal |
| **Delay simulado** | 1-2 segundos por operación |
| **Errores aleatorios** | 20% de probabilidad |
| **Tipos de error** | 4 tipos diferentes |

---

## 🎮 PRUEBA RÁPIDA

Copia y ejecuta esto en una función main():

```dart
Future<void> pruebaPrueba() async {
  // 1. Agregar
  var resultado = await CarritoService.agregarProducto(
    Producto(id: '1', nombre: 'Test', descripcion: '', precio: 100, imagenUrl: '', categoria: ''),
    cantidad: 2,
  );
  print('1. Agregar: ${resultado['success']} ✓');

  // 2. Ver
  var items = CarritoService.obtenerCarrito();
  print('2. Items: ${items.length} ✓');

  // 3. Actualizar
  resultado = await CarritoService.actualizarCantidad('1', 5);
  print('3. Actualizar: ${resultado['success']} ✓');

  // 4. Ver totales
  var totales = CarritoService.calcularTotales();
  print('4. Total: \$${totales['total']!.toStringAsFixed(2)} ✓');

  // 5. Eliminar
  resultado = await CarritoService.eliminarProducto('1');
  print('5. Eliminar: ${resultado['success']} ✓');

  // 6. Vaciar
  await CarritoService.agregarProducto(
    Producto(id: '2', nombre: 'Test2', descripcion: '', precio: 50, imagenUrl: '', categoria: ''),
  );
  resultado = await CarritoService.vaciarCarrito();
  print('6. Vaciar: ${resultado['success']} ✓');
}
```

---

## 📚 DOCUMENTACIÓN

| Documento | Para... |
|-----------|---------|
| **DOCUMENTACION_CARRITO_V2.md** | Detalles técnicos |
| **EJEMPLOS_CARRITO_V2.dart** | 8 ejemplos funcionales |
| **GUIA_PRUEBAS_V2.md** | Cómo probar todo |
| **RESUMEN_V2.md** | Resumen general |

---

## 🔐 VALIDACIONES PRINCIPALES

```dart
// Cantidad
cantidad >= 1 && cantidad <= 10

// Stock total
cantidadActual + cantidadNueva <= 10

// Producto existe
indexWhere((item) => item.producto.id == idProducto) != -1
```

---

## 💡 ERRORES POSIBLES (20%)

```
❌ Stock insuficiente
❌ Error de conexión
❌ Producto no disponible
❌ Sesión expirada
```

Cuando ocurre error:
- ✓ Se muestra mensaje
- ✓ Carrito NO cambia
- ✓ Usuario puede reintentar

---

## 🎓 CONCEPTOS CLAVE

### Async/Await
```dart
// Funciones con delay (1-2s):
await agregarProducto()
await eliminarProducto()
await actualizarCantidad()
await vaciarCarrito()

// Funciones síncronas (instantáneas):
obtenerCarrito()
calcularTotales()
obtenerCantidadItems()
```

### Validación en capas
```
Parámetro → Stock → Existencia → Error aleatorio → Ejecutar
```

### Cálculos
```
Subtotal = Σ(precio × cantidad)
Descuento = Subtotal > $100 ? 10% : 0%
Impuestos = 12% × Subtotal
Total = Subtotal - Descuento + Impuestos
```

---

## ✅ CHECKLIST ANTES DE USAR

- [ ] Archivo actualizado: `lib/services/carrito_service.dart`
- [ ] Compilar sin errores: `flutter pub get`
- [ ] Importar: `import 'package:flutter_application_1/services/carrito_service.dart';`
- [ ] Probar: Una operación simple

---

## 🐛 TROUBLESHOOTING

**P: "No se ven los errores"**  
R: Es normal, solo 20%. Intenta muchas veces.

**P: "¿Cómo cambio stock máximo?"**  
R: Edita `STOCK_MAXIMO_POR_PRODUCTO = 10` en carrito_service.dart

**P: "¿Cómo cambio probabilidad de error?"**  
R: Edita `PROBABILIDAD_ERROR = 5` (1 de cada 5 = 20%)

**P: "¿Cómo cambio descuento?"**  
R: Edita `DESCUENTO_PORCENTAJE = 0.10`

**P: "¿Cómo cambio impuestos?"**  
R: Edita `IMPUESTO_PORCENTAJE = 0.12`

---

## 📞 AYUDA RÁPIDA

**¿Dónde está el código?**
→ `lib/services/carrito_service.dart`

**¿Cómo veo ejemplos?**
→ `EJEMPLOS_CARRITO_V2.dart`

**¿Cómo pruebo?**
→ `GUIA_PRUEBAS_V2.md`

**¿Documentación?**
→ `DOCUMENTACION_CARRITO_V2.md`

---

## 🎉 ¡LISTO!

Sistema de carrito completamente funcional.

**Próximos pasos:**
1. Importar CarritoService en tu código
2. Crear pantalla de carrito para mostrar items
3. Implementar botones eliminar/actualizar
4. Mostrar totales con desglose

---

**Versión:** 2.0  
**Estado:** ✅ Listo para usar  
**Comentarios:** Sí, todos los cambios están comentados
