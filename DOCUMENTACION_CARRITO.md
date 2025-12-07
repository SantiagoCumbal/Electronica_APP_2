## 📋 Documentación: Sistema de Carrito de Compras

### 📝 Resumen de Cambios

Se ha implementado un sistema completo de carrito de compras con las siguientes características:
- ✅ Agregar productos al carrito con cantidad personalizable
- ✅ Simulación de delay de servidor (1-2 segundos)
- ✅ Incremento automático de cantidad si el producto ya existe
- ✅ Manejo de errores simulados
- ✅ Interfaz de usuario intuitiva con indicadores de carga

---

## 📁 Archivos Creados

### 1. **lib/models/carrito_item.dart** ✨ NUEVO
**Propósito:** Define el modelo de un item en el carrito

```dart
class CarritoItem {
  final Producto producto;
  int cantidad;
  
  // Calcula el subtotal (precio × cantidad)
  double obtenerSubtotal()
}
```

**Comentarios en el código:**
- Línea 4: `// MODELO: Representa un item en el carrito` - Define la clase
- Línea 10: `// Calcula el subtotal` - Función auxiliar

---

### 2. **lib/services/carrito_service.dart** ✨ NUEVO
**Propósito:** Servicio principal que gestiona todas las operaciones del carrito

**Función Principal:**
```dart
static Future<Map<String, dynamic>> agregarProducto(
  Producto producto,
  {int cantidad = 1}
)
```

**Pasos del proceso (comentados en el código):**

1. **VALIDACIÓN** (línea 26)
   - Verifica que la cantidad sea mayor a 0
   - Retorna error si es inválida

2. **SIMULACIÓN DE DELAY** (línea 36)
   - Simula 1-2 segundos de comunicación con servidor
   - `Future.delayed(Duration(milliseconds: 1000 + ...))`

3. **SIMULACIÓN DE ERROR** (línea 41)
   - 10% de probabilidad de error simulado
   - Como si el servidor respondiera con fallo

4. **LÓGICA DE CARRITO** (línea 46)
   - Busca si el producto ya existe
   - **Caso 1:** Existe → incrementa cantidad (línea 52)
   - **Caso 2:** Nuevo → agrega a la lista (línea 59)

5. **MANEJO DE ERRORES** (línea 69)
   - Captura cualquier excepción no controlada

**Funciones Auxiliares:**
- `obtenerCarrito()` - Retorna lista de items
- `obtenerTotal()` - Calcula el total
- `obtenerCantidadItems()` - Cuenta items
- `vaciarCarrito()` - Limpia el carrito

---

## 📁 Archivos Modificados

### 3. **lib/screens/producto_detalle_screen.dart** 🔄 MODIFICADO

#### **Importaciones añadidas:**
```dart
import '../services/carrito_service.dart'; // IMPORTACIÓN: Servicio de carrito
```

#### **Variables de estado añadidas:**
```dart
int _cantidadSeleccionada = 1;      // VARIABLE: Cantidad a agregar
bool _agregandoAlCarrito = false;   // VARIABLE: Indica si está cargando
```

#### **Cambios en la UI:**

**1. Botón "Agregar" mejorado (línea ~110)**
```dart
// BOTÓN: Agregar al carrito - Se reemplaza la lógica anterior
onPressed: _agregandoAlCarrito ? null : _manejarAgregarAlCarrito,
icon: _agregandoAlCarrito
    ? SizedBox(
        // Muestra spinner mientras carga
        child: CircularProgressIndicator(...)
      )
    : const Icon(Icons.add_shopping_cart),
label: Text(_agregandoAlCarrito ? "Agregando..." : "Agregar"),
```

**2. Selector de cantidad (línea ~160)**
```dart
// SECCIÓN: Selector de cantidad - Permite elegir cuántos productos agregar
Row(
  children: [
    // Botón disminuir (deshabilitado si cantidad = 1)
    IconButton.filled(
      icon: const Icon(Icons.remove),
      onPressed: _cantidadSeleccionada > 1 ? () { ... } : null,
    ),
    // Display de cantidad actual
    Text(_cantidadSeleccionada.toString()),
    // Botón aumentar
    IconButton.filled(
      icon: const Icon(Icons.add),
      onPressed: () { ... },
    ),
  ],
)
```

#### **Funciones nuevas:**

**1. `_manejarAgregarAlCarrito()` (línea ~210)**
```dart
// FUNCIÓN: Maneja el clic en "Agregar al carrito"
// - Valida la cantidad
// - Llama al servicio CarritoService.agregarProducto()
// - Muestra loading durante la simulación del servidor
// - Muestra mensaje de éxito o error

// CAMBIO DE ESTADO: Mostrar loading
setState(() { _agregandoAlCarrito = true; });

// LLAMADA: Agregar producto al carrito usando CarritoService
final resultado = await CarritoService.agregarProducto(
  producto,
  cantidad: _cantidadSeleccionada,
);

// Resetear cantidad después de agregar exitosamente
setState(() { _cantidadSeleccionada = 1; });
```

**2. `_manejarComprar()` (línea ~245)**
```dart
// FUNCIÓN: Maneja el clic en "Comprar ahora"
// - Simplemente llama a agregar al carrito y navega
// En una app real, aquí iría la navegación al carrito o checkout
```

**3. `_mostrarExito()` (línea ~250)**
```dart
// FUNCIÓN: Muestra notificación de éxito con SnackBar
// Incluye icono de check y fondo verde
// Duración: 2 segundos
```

**4. `_mostrarError()` (línea ~270)**
```dart
// FUNCIÓN: Muestra notificación de error con SnackBar
// Incluye icono de error y fondo rojo
// Duración: 2 segundos
```

---

## 🎯 Flujo de Funcionalidad

```
┌─────────────────────────────────────────────────────────────────┐
│                    USUARIO HACE CLIC EN "AGREGAR"               │
└──────────────────────────┬──────────────────────────────────────┘
                           │
                           ▼
                ┌──────────────────────────┐
                │ _manejarAgregarAlCarrito │
                │   (valida cantidad)      │
                └──────────────┬───────────┘
                               │
                               ▼
                    ┌──────────────────────────┐
                    │ Mostrar loading/spinner  │
                    │ (setState: agregando=true)│
                    └──────────────┬───────────┘
                                   │
                                   ▼
                    ┌─────────────────────────────────────┐
                    │ CarritoService.agregarProducto()    │
                    │                                      │
                    │ 1. Validar cantidad                 │
                    │ 2. Simular delay 1-2 segundos       │
                    │ 3. Simular error (10% probabilidad) │
                    │ 4. Buscar si existe el producto     │
                    │    - Si existe: incrementar cantidad│
                    │    - Si no existe: agregarlo        │
                    │ 5. Retornar {success, mensaje}      │
                    └──────────────┬──────────────────────┘
                                   │
                                   ▼
                    ┌──────────────────────────────┐
                    │ Ocultar loading              │
                    │ (setState: agregando=false)  │
                    └──────────────┬───────────────┘
                                   │
                    ┌──────────────┴──────────────┐
                    │                             │
                    ▼                             ▼
        ┌──────────────────────┐     ┌──────────────────────┐
        │ ¿Éxito?              │     │ ¿Error?              │
        │                      │     │                      │
        │ SÍ → mostrarExito()  │     │ SÍ → mostrarError()  │
        │     resetear cantidad│     │     cantidad = 1     │
        │                      │     │                      │
        │ SnackBar verde + ✓   │     │ SnackBar rojo + ✗    │
        └──────────────────────┘     └──────────────────────┘
```

---

## 🧪 Casos de Uso

### Caso 1: Agregar producto nuevo
```
Usuario selecciona "Laptop Pro" con cantidad 2
↓
CarritoService.agregarProducto(Laptop, cantidad: 2)
↓
Espera 1-2 segundos (simulando servidor)
↓
Laptop no existe en carrito
↓
Se agrega: {producto: Laptop, cantidad: 2}
↓
✅ Notificación: "Laptop Pro agregado al carrito"
```

### Caso 2: Agregar producto existente
```
Usuario ya tiene "Auriculares BT" (cantidad: 1) en carrito
Usuario selecciona "Auriculares BT" cantidad 3
↓
CarritoService.agregarProducto(Auriculares, cantidad: 3)
↓
Espera 1-2 segundos
↓
Auriculares YA EXISTE en carrito
↓
Se incrementa: cantidad 1 → cantidad 4
↓
✅ Notificación: "Cantidad actualizada a 4"
```

### Caso 3: Error simulado
```
Usuario intenta agregar producto
↓
CarritoService.agregarProducto()
↓
Simulación aleatoria: Error del servidor (10%)
↓
❌ Notificación: "Error al conectar con el servidor. Intenta nuevamente."
```

---

## 🔧 Características Técnicas

### Delay de Servidor
```dart
// Simula 1-2 segundos aleatorios
await Future.delayed(
  Duration(milliseconds: 1000 + (DateTime.now().millisecond % 1000)),
);
```

### Error Simulado
```dart
// 10% de probabilidad de fallo
if (DateTime.now().millisecond % 10 == 0) {
  return { 'success': false, ... };
}
```

### Búsqueda de Producto Existente
```dart
// Busca por ID del producto
final indexProductoExistente = _carrito.indexWhere(
  (item) => item.producto.id == producto.id,
);
```

---

## 📊 Estructura del Retorno

La función `agregarProducto()` retorna un mapa con:

**Si es exitoso:**
```dart
{
  'success': true,
  'mensaje': 'Laptop Pro agregado al carrito' o 'Cantidad actualizada a 2',
  'productoNombre': 'Laptop Pro',
  'nuevaCantidad': 2,
}
```

**Si hay error:**
```dart
{
  'success': false,
  'mensaje': 'Descripción del error',
  'codigoError': 'CANTIDAD_INVALIDA' o 'ERROR_SERVIDOR' o 'ERROR_NO_CONTROLADO',
}
```

---

## 🎨 UI/UX Mejoras

✅ **Botón con estado de carga**
- Muestra spinner mientras carga
- Deshabilitado durante la operación
- Texto dinámico: "Agregar" → "Agregando..."

✅ **Selector de cantidad**
- Botón `-` deshabilitado cuando cantidad = 1
- Botón `+` siempre habilitado
- Display visual de la cantidad actual

✅ **Notificaciones mejoradas**
- Colores: Verde (éxito), Rojo (error)
- Iconos: Check (✓), Error (✗)
- Posición flotante con margen
- Duración: 2 segundos

---

## 🚀 Próximas Mejoras Sugeridas

1. **Persistencia de datos:** Guardar carrito en SharedPreferences
2. **Pantalla de carrito:** Mostrar todos los items agregados
3. **Integración real:** Reemplazar delay simulado con llamadas HTTP
4. **Autenticación:** Validar usuario antes de agregar
5. **Analytics:** Rastrear productos agregados
6. **Sincronización:** Actualizar carrito en tiempo real

---

**¡Sistema de carrito implementado correctamente! ✨**
