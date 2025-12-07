# 🛒 EXTENSIÓN DEL SISTEMA DE CARRITO - FUNCIONALIDADES COMPLETAS

**Fecha:** Diciembre 6, 2025  
**Versión:** 2.0  
**Estado:** ✅ **COMPLETADO**

---

## 📋 NUEVAS FUNCIONALIDADES IMPLEMENTADAS

### ✅ 1. Eliminar Producto del Carrito
**Función:** `eliminarProducto(idProducto)`  
**Ubicación:** `lib/services/carrito_service.dart` línea 140  
**Descripción:** Remueve completamente un producto del carrito

```dart
// Ejemplo de uso:
final resultado = await CarritoService.eliminarProducto('1');

// Retorna:
{
  'success': true,
  'mensaje': 'Laptop Pro eliminado del carrito',
  'productoNombre': 'Laptop Pro',
}
```

**Validaciones:**
- ID de producto no vacío
- Producto existe en carrito
- Simula delay 1-2 segundos
- Simula error 20%

---

### ✅ 2. Actualizar Cantidad de Producto
**Función:** `actualizarCantidad(idProducto, nuevaCantidad)`  
**Ubicación:** `lib/services/carrito_service.dart` línea 210  
**Descripción:** Modifica la cantidad de un producto específico

```dart
// Ejemplo de uso:
final resultado = await CarritoService.actualizarCantidad('1', 5);

// Retorna:
{
  'success': true,
  'mensaje': 'Cantidad actualizada de 2 a 5',
  'productoNombre': 'Laptop Pro',
  'cantidadAnterior': 2,
  'nuevaCantidad': 5,
}
```

**Validaciones:**
- nuevaCantidad >= 1
- nuevaCantidad <= 10 (stock máximo)
- Producto existe en carrito
- Simula delay 1-2 segundos
- Simula error 20%

---

### ✅ 3. Obtener Items del Carrito
**Función:** `obtenerCarrito()`  
**Ubicación:** `lib/services/carrito_service.dart` línea 287  
**Descripción:** Retorna lista de todos los items

```dart
// Ejemplo de uso:
final items = CarritoService.obtenerCarrito();

// items es List<CarritoItem>
// Cada CarritoItem contiene:
//   - producto: Producto
//   - cantidad: int
//   - obtenerSubtotal(): double
```

**Características:**
- Retorna copia (no original)
- Función síncrona (acceso directo)
- Segura para modificaciones externas

---

### ✅ 4. Vaciar Carrito Completo
**Función:** `vaciarCarrito()`  
**Ubicación:** `lib/services/carrito_service.dart` línea 297  
**Descripción:** Elimina todos los productos

```dart
// Ejemplo de uso:
final resultado = await CarritoService.vaciarCarrito();

// Retorna:
{
  'success': true,
  'mensaje': 'Carrito vaciado (3 productos removidos)',
  'productosRemovidos': 3,
}
```

**Comportamiento:**
- Simula confirmación con delay
- Valida que no esté vacío
- Simula error 20%

---

### ✅ 5. Calcular Totales (Subtotal, Descuento, Impuestos, Total)
**Función:** `calcularTotales()`  
**Ubicación:** `lib/services/carrito_service.dart` línea 338  
**Descripción:** Calcula desglose completo de precios

```dart
// Ejemplo de uso:
final totales = CarritoService.calcularTotales();

// Retorna:
{
  'subtotal': 1500.00,      // Suma de (precio × cantidad)
  'descuento': 150.00,      // 10% si subtotal > $100
  'impuestos': 180.00,      // 12% sobre subtotal
  'total': 1530.00,         // subtotal - descuento + impuestos
}
```

**Fórmula:**
```
Subtotal = Σ(precio × cantidad)
Descuento = 10% de Subtotal si Subtotal > $100, else 0
Impuestos = 12% de Subtotal
Total Final = Subtotal - Descuento + Impuestos
```

**Ejemplo con cálculo:**
```
3 Laptops: 3 × $1000 = $3000
2 Auriculares: 2 × $100 = $200
├─ Subtotal: $3200
├─ Descuento (10% de $3200): -$320
├─ Impuestos (12% de $3200): +$384
└─ Total: $3200 - $320 + $384 = $3264
```

---

## 🎯 SIMULACIÓN DE ERRORES (20% PROBABILIDAD)

### 4 Tipos de Errores Implementados

El servicio simula aleatoriamente (20% de probabilidad) estos errores:

#### 1. "Stock Insuficiente"
```dart
{
  'success': false,
  'mensaje': 'Stock insuficiente. Por favor, intenta con menor cantidad.',
  'codigoError': 'STOCK_INSUFICIENTE',
}
```

#### 2. "Error de Conexión"
```dart
{
  'success': false,
  'mensaje': 'Error de conexión. Verifica tu internet e intenta nuevamente.',
  'codigoError': 'ERROR_CONEXION',
}
```

#### 3. "Producto No Disponible"
```dart
{
  'success': false,
  'mensaje': 'Producto no disponible en este momento.',
  'codigoError': 'PRODUCTO_NO_DISPONIBLE',
}
```

#### 4. "Sesión Expirada"
```dart
{
  'success': false,
  'mensaje': 'Sesión expirada. Por favor, inicia sesión nuevamente.',
  'codigoError': 'SESION_EXPIRADA',
}
```

### Comportamiento al Error:
- ✓ Mostrar SnackBar con mensaje de error
- ✓ **No** modificar el carrito
- ✓ Permitir al usuario reintentar
- ✓ Retorna `success: false`

---

## 📊 TABLA DE FUNCIONES

| Función | Parámetros | Retorna | Async | Descripción |
|---------|-----------|---------|-------|------------|
| `agregarProducto()` | producto, cantidad | Map | ✅ | Agrega o incrementa |
| `eliminarProducto()` | idProducto | Map | ✅ | Elimina completamente |
| `actualizarCantidad()` | idProducto, nuevaCantidad | Map | ✅ | Modifica cantidad |
| `obtenerCarrito()` | - | List<CarritoItem> | ❌ | Obtiene todos items |
| `vaciarCarrito()` | - | Map | ✅ | Vacía completamente |
| `calcularTotales()` | - | Map<String, double> | ❌ | Calcula precios |
| `obtenerCantidadItems()` | - | int | ❌ | Cantidad de items |

---

## 🔐 VALIDACIONES IMPLEMENTADAS

### En `agregarProducto()`:
- ✅ cantidad > 0
- ✅ cantidad + existente <= 10 (stock)
- ✅ No duplicados (incrementa si existe)

### En `eliminarProducto()`:
- ✅ ID no vacío
- ✅ Producto existe en carrito

### En `actualizarCantidad()`:
- ✅ nuevaCantidad >= 1
- ✅ nuevaCantidad <= 10
- ✅ Producto existe en carrito

### En `vaciarCarrito()`:
- ✅ Carrito no está vacío

### Comunes a todas:
- ✅ Delay 1-2 segundos simulado
- ✅ Error 20% simulado
- ✅ Try-catch para excepciones

---

## 💾 CONSTANTES DEFINIDAS

```dart
// Stock máximo por producto
static const int STOCK_MAXIMO_POR_PRODUCTO = 10;

// Probabilidad de error (1 de cada 5 = 20%)
static const int PROBABILIDAD_ERROR = 5;

// Descuento aplicado si subtotal > $100
static const double DESCUENTO_PORCENTAJE = 0.10; // 10%
static const double DESCUENTO_MINIMO = 100.0;

// Impuesto aplicado
static const double IMPUESTO_PORCENTAJE = 0.12; // 12%
```

Estas constantes se pueden cambiar fácilmente según necesidades.

---

## 🎮 CASOS DE USO COMPLETOS

### Caso 1: Flujo Completo de Compra

```dart
// 1. Agregar producto
var resultado = await CarritoService.agregarProducto(laptop, cantidad: 2);
// ✓ "Laptop agregado al carrito"

// 2. Agregar otro producto
resultado = await CarritoService.agregarProducto(auriculares, cantidad: 1);
// ✓ "Auriculares agregado al carrito"

// 3. Aumentar cantidad
resultado = await CarritoService.actualizarCantidad(laptop.id, 5);
// ✓ "Cantidad actualizada de 2 a 5"

// 4. Ver carrito
final items = CarritoService.obtenerCarrito();
// items.length = 2 (laptop x5, auriculares x1)

// 5. Calcular totales
final totales = CarritoService.calcularTotales();
// subtotal: 5000 + 100 = 5100
// descuento: 510 (10% de 5100)
// impuestos: 612 (12% de 5100)
// total: 5202

// 6. Eliminar un producto
resultado = await CarritoService.eliminarProducto(auriculares.id);
// ✓ "Auriculares eliminado del carrito"

// 7. Vaciar carrito
resultado = await CarritoService.vaciarCarrito();
// ✓ "Carrito vaciado (1 productos removidos)"
```

### Caso 2: Manejo de Errores

```dart
// Intentar agregar cantidad excesiva
final resultado = await CarritoService.agregarProducto(producto, cantidad: 15);
// ✗ "Cantidad solicitada excede el stock. Máximo: 10"

// Intentar actualizar a cantidad inválida
final resultado = await CarritoService.actualizarCantidad(id, 0);
// ✗ "La cantidad debe ser al menos 1"

// Intentar eliminar producto inexistente
final resultado = await CarritoService.eliminarProducto('999');
// ✗ "Producto no encontrado en el carrito"

// Error simulado aleatorio (20% chance)
// ✗ "Stock insuficiente..."
// ✗ "Error de conexión..."
// ✗ "Producto no disponible..."
// ✗ "Sesión expirada..."
```

---

## 🔄 FLUJO DE OPERACIONES

```
┌─────────────────────────────────────────────────────────────┐
│                 OPERACIÓN DEL USUARIO                       │
│          (Agregar/Eliminar/Actualizar/etc)                  │
└─────────────────────────┬───────────────────────────────────┘
                          │
                          ▼
          ┌───────────────────────────────┐
          │  VALIDACIÓN DE PARÁMETROS    │
          │  (cantidad, ID, valores)      │
          └───────────────┬───────────────┘
                          │
                    ✓ Válido │ ✗ Inválido
                          │     │
                          │     └──► Retornar error
                          │
                          ▼
          ┌───────────────────────────────┐
          │  SIMULAR DELAY 1-2s           │
          │  (Future.delayed)              │
          └───────────────┬───────────────┘
                          │
                          ▼
          ┌───────────────────────────────┐
          │  GENERAR ERROR ALEATORIO      │
          │  (20% probabilidad)            │
          └───────────────┬───────────────┘
                          │
                    ✓ Sin error  │ ✗ Con error (20%)
                          │           │
                          │           └──► Retornar error sin modificar
                          │
                          ▼
          ┌───────────────────────────────┐
          │  EJECUTAR OPERACIÓN           │
          │  (agregar/eliminar/etc)        │
          └───────────────┬───────────────┘
                          │
                          ▼
          ┌───────────────────────────────┐
          │  ACTUALIZAR CARRITO           │
          │  (_carrito list)               │
          └───────────────┬───────────────┘
                          │
                          ▼
          ┌───────────────────────────────┐
          │  RETORNAR ÉXITO               │
          │  {success: true, ...}         │
          └───────────────────────────────┘
```

---

## 📝 STOCK SIMULADO

**Constante:** `STOCK_MAXIMO_POR_PRODUCTO = 10`

Esto significa:
- Cada producto tiene máximo 10 unidades disponibles
- No se puede agregar más de 10 de un producto
- Se valida en:
  - `agregarProducto()`: Al agregar cantidad total
  - `actualizarCantidad()`: Al actualizar a nueva cantidad

**Ejemplo:**
```dart
// Producto 1: Laptop (stock: 10)
await CarritoService.agregarProducto(laptop, cantidad: 8);  // ✓ OK
await CarritoService.agregarProducto(laptop, cantidad: 3);  // ✗ Error (8+3 > 10)

// Producto 2: Auriculares (stock: 10)
await CarritoService.agregarProducto(auriculares, cantidad: 5); // ✓ OK
await CarritoService.actualizarCantidad(auriculares.id, 15);    // ✗ Error (15 > 10)
```

---

## 📊 ESTRUCTURA DE RESPUESTA

### Respuesta Exitosa (Agregar)
```dart
{
  'success': true,
  'mensaje': 'Producto agregado al carrito',
  'productoNombre': 'Laptop Pro',
  'nuevaCantidad': 2,
}
```

### Respuesta Exitosa (Eliminar)
```dart
{
  'success': true,
  'mensaje': 'Laptop Pro eliminado del carrito',
  'productoNombre': 'Laptop Pro',
}
```

### Respuesta Exitosa (Actualizar)
```dart
{
  'success': true,
  'mensaje': 'Cantidad actualizada de 2 a 5',
  'productoNombre': 'Laptop Pro',
  'cantidadAnterior': 2,
  'nuevaCantidad': 5,
}
```

### Respuesta Exitosa (Vaciar)
```dart
{
  'success': true,
  'mensaje': 'Carrito vaciado (3 productos removidos)',
  'productosRemovidos': 3,
}
```

### Respuesta Error (Cualquiera)
```dart
{
  'success': false,
  'mensaje': 'Descripción del error',
  'codigoError': 'CODIGO_ERROR',
}
```

### Totales (Sin error posible)
```dart
{
  'subtotal': 1500.00,
  'descuento': 150.00,
  'impuestos': 180.00,
  'total': 1530.00,
}
```

---

## 🔑 CÓDIGOS DE ERROR

| Código | Significado | Función |
|--------|-----------|---------|
| `CANTIDAD_INVALIDA` | Cantidad <= 0 | agregarProducto, actualizarCantidad |
| `STOCK_INSUFICIENTE` | Excede 10 unidades | agregarProducto, actualizarCantidad, Error aleatorio |
| `PRODUCTO_NO_ENCONTRADO` | No existe en carrito | eliminarProducto, actualizarCantidad |
| `CARRITO_VACIO` | Intenta vaciar vacío | vaciarCarrito |
| `ID_INVALIDO` | ID vacío o inválido | eliminarProducto |
| `ERROR_CONEXION` | Simular fallo | Error aleatorio (20%) |
| `PRODUCTO_NO_DISPONIBLE` | Simular no disponible | Error aleatorio (20%) |
| `SESION_EXPIRADA` | Simular sesión caída | Error aleatorio (20%) |
| `ERROR_NO_CONTROLADO` | Excepción no esperada | Cualquier función |

---

## 📚 MÉTODOS PRIVADOS

### `_simularDelayServidor()`
- **Ubicación:** línea 380
- **Propósito:** Esperar 1-2 segundos
- **Implementación:** `Future.delayed()` con rango aleatorio

### `_generarErrorAleatorio()`
- **Ubicación:** línea 387
- **Propósito:** Retornar error 20% o null
- **Probabilidad:** 1 de cada 5
- **Errores:** 4 tipos diferentes

---

## 🎓 DIFERENCIAS CON VERSIÓN 1.0

### Versión 1.0 (Original)
- ✅ Agregar productos
- ✅ Validación básica
- ✅ Delay 1-2s
- ✅ Error 10%
- ✅ Obtener carrito
- ✅ Calcular total (simple)

### Versión 2.0 (Nueva)
- ✅ TODO LO ANTERIOR
- ✅ **Eliminar productos** ✨
- ✅ **Actualizar cantidad** ✨
- ✅ **Validación de stock** (máximo 10) ✨
- ✅ **Error 20% (4 tipos)** ✨
- ✅ **Vaciar carrito asíncrono** ✨
- ✅ **Cálculo de descuentos** ✨
- ✅ **Cálculo de impuestos** ✨
- ✅ **Desglose completo de totales** ✨

---

## ✅ REQUISITOS CUMPLIDOS

- [x] Eliminar producto del carrito
- [x] Simular delay de red
- [x] Actualizar cantidad de un producto
- [x] Validar cantidad >= 1
- [x] Validar stock disponible (10 máx)
- [x] Obtener items del carrito
- [x] Vaciar carrito completo
- [x] Simular confirmación de operación
- [x] Calcular subtotal
- [x] Calcular descuento (10% si > $100)
- [x] Calcular impuestos (12%)
- [x] Calcular total final
- [x] Simular errores (20% probabilidad)
- [x] 4 tipos de errores diferentes
- [x] Mostrar SnackBar con error
- [x] No modificar carrito si hay error
- [x] Permitir reintentar

---

**Versión:** 2.0  
**Estado:** ✅ Completado  
**Fecha:** Diciembre 6, 2025
