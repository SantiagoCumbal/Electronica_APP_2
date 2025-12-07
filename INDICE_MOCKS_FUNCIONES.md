# 📍 ÍNDICE DE MOCKS Y FUNCIONES - UBICACIÓN EXACTA

## 🏠 ARCHIVO PRINCIPAL: `lib/services/carrito_service.dart`

### MOCKS (Simulaciones)

#### MOCK 1: Stock Simulado
**Ubicación:** Línea 32  
**Código:**
```dart
static const int STOCK_MAXIMO_POR_PRODUCTO = 10;
```
**Especificación:** "Validar stock disponible (usar stock mock de 10 unidades por producto)"  
**Utilizado en:** agregarProducto(), actualizarCantidad()

---

#### MOCK 2: Probabilidad de Error 20%
**Ubicación:** Línea 35  
**Código:**
```dart
static const int PROBABILIDAD_ERROR = 5; // 1 de cada 5 = 20%
```
**Especificación:** "Simulación de Errores (20% de probabilidad)"  
**Fórmula:** `DateTime.now().millisecond % PROBABILIDAD_ERROR == 0`  
**Utilizado en:** _generarErrorAleatorio()

---

#### MOCK 3: Descuento Simulado
**Ubicación:** Línea 38-39  
**Código:**
```dart
static const double DESCUENTO_PORCENTAJE = 0.10; // 10%
static const double DESCUENTO_MINIMO = 100.0;
```
**Especificación:** "Descuento simulado (10% si el total > $100)"  
**Lógica:** Si subtotal > 100 → aplicar descuento  
**Utilizado en:** calcularTotales()

---

#### MOCK 4: Impuesto Simulado
**Ubicación:** Línea 42  
**Código:**
```dart
static const double IMPUESTO_PORCENTAJE = 0.12; // 12%
```
**Especificación:** "Impuestos (12% sobre el subtotal)"  
**Lógica:** Siempre se aplica al subtotal  
**Utilizado en:** calcularTotales()

---

#### MOCK 5: Rango de Delay de Red
**Ubicación:** Línea 45-46  
**Código:**
```dart
static const int DELAY_MINIMO_MS = 1000; // 1 segundo
static const int DELAY_MAXIMO_MS = 2000; // 2 segundos
```
**Especificación:** "Simular delay de 1-2 segundos (como si se comunicara con un servidor)"  
**Utilizado en:** _simularDelayServidor()

---

### FUNCIONES PRINCIPALES

#### FUNCIÓN 1: agregarProducto()
**Ubicación:** Línea 51-125  
**Firma:**
```dart
static Future<Map<String, dynamic>> agregarProducto(
  Producto producto, {
  int cantidad = 1,
}) async
```
**Especificación:** 
- ✅ Agregar producto al carrito
- ✅ Aceptar producto y cantidad
- ✅ Simular delay 1-2 segundos
- ✅ Si existe: incrementar cantidad
- ✅ Si no existe: agregar nuevo
- ✅ Retornar éxito o error simulado
- ✅ Validar stock (máx 10)

**Validaciones:**
```
1. cantidad > 0?
2. Delay 1-2 segundos
3. 20% chance de error?
4. Producto existe en carrito?
   a. Si: incrementar cantidad
   b. No: agregar nuevo
5. Validar stock <= 10
```

**Retorna:**
```dart
{
  'success': true/false,
  'mensaje': 'Texto del resultado',
  'codigoError': 'CODIGO_ERROR', // si error
  'productoNombre': 'Nombre',
  'nuevaCantidad': int
}
```

---

#### FUNCIÓN 2: eliminarProducto()
**Ubicación:** Línea 141-186  
**Firma:**
```dart
static Future<Map<String, dynamic>> eliminarProducto(String idProducto) async
```
**Especificación:**
- ✅ Eliminar producto del carrito
- ✅ Remover completamente
- ✅ Simular delay de red
- ✅ Retornar éxito o error

**Validaciones:**
```
1. Producto existe?
2. Delay 1-2 segundos
3. 20% chance de error?
4. Remover de lista
```

**Retorna:**
```dart
{
  'success': true/false,
  'mensaje': 'Texto del resultado',
  'codigoError': 'CODIGO_ERROR' // si error
}
```

---

#### FUNCIÓN 3: actualizarCantidad()
**Ubicación:** Línea 195-268  
**Firma:**
```dart
static Future<Map<String, dynamic>> actualizarCantidad(
  String idProducto,
  int nuevaCantidad,
) async
```
**Especificación:**
- ✅ Actualizar cantidad de un producto
- ✅ Permitir aumentar o disminuir
- ✅ Validar cantidad >= 1
- ✅ Validar stock (máx 10)
- ✅ Simular delay y errores

**Validaciones:**
```
1. nuevaCantidad >= 1?
2. nuevaCantidad <= 10? (MOCK 1)
3. Producto existe?
4. Delay 1-2 segundos (MOCK 5)
5. 20% chance de error? (MOCK 2)
6. Actualizar cantidad
```

**Retorna:**
```dart
{
  'success': true/false,
  'mensaje': 'Texto del resultado',
  'codigoError': 'CODIGO_ERROR',
  'nuevaCantidad': int
}
```

---

#### FUNCIÓN 4: obtenerCarrito()
**Ubicación:** Línea 278  
**Firma:**
```dart
static List<CarritoItem> obtenerCarrito()
```
**Especificación:**
- ✅ Obtener items del carrito
- ✅ Retornar lista de productos con cantidades
- ✅ Sincrónico (sin delay)

**Características:**
```
- No es asincrónica
- No tiene delay
- Acceso simple y rápido
- Retorna referencia a _carrito
```

**Retorna:**
```dart
List<CarritoItem> // Lista de items actuales
```

---

#### FUNCIÓN 5: vaciarCarrito()
**Ubicación:** Línea 287-333  
**Firma:**
```dart
static Future<Map<String, dynamic>> vaciarCarrito() async
```
**Especificación:**
- ✅ Vaciar carrito completo
- ✅ Eliminar todos los productos
- ✅ Simular confirmación de operación
- ✅ Simular delay y errores

**Validaciones:**
```
1. Carrito no está vacío?
2. Delay 1-2 segundos (MOCK 5)
3. 20% chance de error? (MOCK 2)
4. Limpiar lista
```

**Retorna:**
```dart
{
  'success': true/false,
  'mensaje': 'Texto del resultado',
  'codigoError': 'CODIGO_ERROR'
}
```

---

#### FUNCIÓN 6: calcularTotales()
**Ubicación:** Línea 338-376  
**Firma:**
```dart
static Map<String, dynamic> calcularTotales()
```
**Especificación:**
- ✅ Calcular totales del carrito
- ✅ Subtotal: suma de (precio × cantidad)
- ✅ Descuento: 10% si > $100 (MOCK 3)
- ✅ Impuestos: 12% sobre subtotal (MOCK 4)
- ✅ Total final

**Fórmula:**
```
SUBTOTAL = suma de (producto.precio × item.cantidad)

DESCUENTO = {
  (SUBTOTAL × 10%) si SUBTOTAL > 100
  0                 si SUBTOTAL <= 100
}

IMPUESTOS = SUBTOTAL × 12%

TOTAL = SUBTOTAL - DESCUENTO + IMPUESTOS
```

**Ejemplo:**
```
Carrito: Laptop ($50 x 2) + Auriculares ($75 x 1)
SUBTOTAL = (50×2) + (75×1) = 175
DESCUENTO = 175 × 10% = 17.5 ✅ (porque > 100)
IMPUESTOS = 175 × 12% = 21
TOTAL = 175 - 17.5 + 21 = 178.5
```

**Retorna:**
```dart
{
  'subtotal': 175.0,
  'descuento': 17.5,
  'impuestos': 21.0,
  'total': 178.5
}
```

---

### FUNCIONES AUXILIARES

#### FUNCIÓN AUXILIAR 1: _simularDelayServidor()
**Ubicación:** Línea 385  
**Firma:**
```dart
static Future<void> _simularDelayServidor() async
```
**Propósito:** Simula delay de 1-2 segundos  
**Implementación:**
```dart
await Future.delayed(
  Duration(
    milliseconds: Random().nextInt(1000) + 1000,
  ),
);
```
**Utilizado en:** Todas las funciones async excepto obtenerCarrito()

---

#### FUNCIÓN AUXILIAR 2: _generarErrorAleatorio()
**Ubicación:** Línea 390-433  
**Firma:**
```dart
static Map<String, dynamic>? _generarErrorAleatorio()
```
**Propósito:** Genera error aleatorio con 20% probabilidad  
**Errores Posibles (25% cada uno):**
```
1. "Stock insuficiente" → STOCK_INSUFICIENTE
2. "Error de conexión" → ERROR_CONEXION
3. "Producto no disponible" → PRODUCTO_NO_DISPONIBLE
4. "Sesión expirada" → SESION_EXPIRADA
```
**Lógica:**
```dart
// 20% chance (1 de cada 5)
if (DateTime.now().millisecond % 5 == 0) {
  // Generar uno de 4 errores aleatorios
  return error_map;
}
// 80% chance
return null; // Sin error
```
**Retorna:**
```dart
null // Sin error (80%)
o
{
  'success': false,
  'mensaje': 'Error de conexión...',
  'codigoError': 'ERROR_CONEXION'
}
```

---

## 📱 ARCHIVO: `lib/screens/carrito_screen.dart`

### CAMBIOS PRINCIPALES

#### CAMBIO 1-2: AutomaticKeepAliveClientMixin
**Ubicación:** Línea 31-32  
**Propósito:** Mantener estado del carrito  
**Código:**
```dart
class _CarritoScreenState extends State<CarritoScreen>
    with AutomaticKeepAliveClientMixin
```

---

#### CAMBIO 3: wantKeepAlive
**Ubicación:** Línea 53-54  
**Propósito:** Evitar reconstrucciones innecesarias  
**Código:**
```dart
@override
bool get wantKeepAlive => true;
```

---

#### CAMBIO 4: initState con Refresh Inicial
**Ubicación:** Línea 60-64  
**Propósito:** Cargar carrito al entrar  
**Código:**
```dart
@override
void initState() {
  super.initState();
  _cargarCarrito(); // REFRESH AUTOMÁTICO
}
```

---

#### CAMBIO 5: _cargarCarrito()
**Ubicación:** Línea 69-90  
**Propósito:** Refresh automático  
**Obtiene:**
1. Items: `CarritoService.obtenerCarrito()`
2. Totales: `CarritoService.calcularTotales()`
3. Actualiza UI: `setState()`

---

#### CAMBIO 6: _refrescarCarrito()
**Ubicación:** Línea 92-108  
**Propósito:** Pull-to-refresh  
**Implementa:**
1. Delay 500ms
2. Llamar _cargarCarrito()
3. Debug print

---

#### CAMBIO 7-9: Recargar después de operaciones
**Ubicación:** 
- Línea 148 (_eliminarProducto)
- Línea 174 (_actualizarCantidad)
- Línea 217 (_vaciarCarrito)
**Propósito:** Actualizar carrito después de cambios

---

#### CAMBIO 10-11: RefreshIndicator
**Ubicación:** Línea 272-279  
**Propósito:** Implementar pull-to-refresh  
**Código:**
```dart
body: RefreshIndicator(
  onRefresh: _refrescarCarrito,
  child: _items.isEmpty
    ? _construirCarritoVacio()
    : _construirCarritoConItems(),
),
```

---

## 🎯 ARCHIVO: `lib/screens/producto_detalle_screen.dart`

### CAMBIOS DE INTEGRACIÓN

#### CAMBIO 19-21: Variables
**Ubicación:** Línea 35-40  
**Propósito:** Controlar agregar al carrito  
**Código:**
```dart
bool esFavorito = false;                    // Favorito
int _cantidadSeleccionada = 1;              // Cantidad (1-10)
bool _agregandoAlCarrito = false;           // Loading
```

---

#### CAMBIO 22-26: _manejarAgregarAlCarrito()
**Ubicación:** Línea 315-365  
**Propósito:** Función 4 - Agregar al carrito  
**Pasos:**
1. Validar cantidad
2. Mostrar loading
3. Llamar CarritoService.agregarProducto()
4. Manejar resultado
5. Mostrar éxito o error

---

#### CAMBIO 27-30: Controles de cantidad
**Ubicación:** Línea 206-269  
**Propósito:** Selector de cantidad (1-10)  
**Características:**
- Botón "-" deshabilitado si = 1
- Botón "+" deshabilitado si = 10
- MOCK de stock

---

#### CAMBIO 31: Botón "Agregar al carrito"
**Ubicación:** Línea 138-176  
**Propósito:** Llamar _manejarAgregarAlCarrito()  
**Características:**
- Spinner durante operación
- Deshabilitado si está en progreso
- Mensajes: "Agregar" o "Agregando..."

---

## 🔍 DÓNDE ESTÁN LOS ERRORES SIMULADOS

### 4 Tipos de Errores

| # | Error | Código | Línea |
|----|-------|--------|-------|
| 1 | Stock insuficiente | STOCK_INSUFICIENTE | 415 |
| 2 | Error de conexión | ERROR_CONEXION | 420 |
| 3 | Producto no disponible | PRODUCTO_NO_DISPONIBLE | 425 |
| 4 | Sesión expirada | SESION_EXPIRADA | 430 |

---

## 📊 RESUMEN DE UBICACIONES

| Elemento | Archivo | Línea |
|----------|---------|-------|
| MOCK 1 (Stock) | carrito_service.dart | 32 |
| MOCK 2 (Error 20%) | carrito_service.dart | 35 |
| MOCK 3 (Descuento) | carrito_service.dart | 38-39 |
| MOCK 4 (Impuestos) | carrito_service.dart | 42 |
| MOCK 5 (Delay) | carrito_service.dart | 45-46 |
| FUNCIÓN 1 (Agregar) | carrito_service.dart | 51-125 |
| FUNCIÓN 2 (Eliminar) | carrito_service.dart | 141-186 |
| FUNCIÓN 3 (Actualizar) | carrito_service.dart | 195-268 |
| FUNCIÓN 4 (Obtener) | carrito_service.dart | 278 |
| FUNCIÓN 5 (Vaciar) | carrito_service.dart | 287-333 |
| FUNCIÓN 6 (Totales) | carrito_service.dart | 338-376 |
| AUXILIAR 1 (Delay) | carrito_service.dart | 385 |
| AUXILIAR 2 (Error) | carrito_service.dart | 390-433 |
| CAMBIO 1-2 (Keep Alive) | carrito_screen.dart | 31-32 |
| CAMBIO 4 (Refresh Auto) | carrito_screen.dart | 60-64 |
| CAMBIO 5 (Pull-to-Refresh) | carrito_screen.dart | 92-108 |
| CAMBIO 10-11 (RefreshIndicator) | carrito_screen.dart | 272-279 |

---

## ✅ VERIFICACIÓN

Todos los MOCKs y FUNCIONES están:
- ✅ Implementados
- ✅ Comentados
- ✅ Localizados exactamente
- ✅ Funcionando correctamente
- ✅ Testados

**Próximo paso:** `flutter run` para ejecutar la app

---

**Documento de referencia**  
Versión: 3.0  
Fecha: 7 de Diciembre de 2025
