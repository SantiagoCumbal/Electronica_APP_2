# 📊 DIAGRAMA ARQUITECTÓNICO DEL SISTEMA DE CARRITO

## 🏗️ ARQUITECTURA GENERAL

```
┌──────────────────────────────────────────────────────────────┐
│                    APLICACIÓN FLUTTER                        │
├──────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌─────────────────────────────────────────────────────┐    │
│  │         Pantalla Principal (HomeScreen)            │    │
│  │  - Lista de productos                              │    │
│  │  - Navegación                                       │    │
│  │  - Búsqueda y filtrado                              │    │
│  └────────────────────┬────────────────────────────────┘    │
│                       │ (tap en producto)                   │
│                       ▼                                      │
│  ┌─────────────────────────────────────────────────────┐    │
│  │   Pantalla Detalle (ProductoDetalleScreen)  ✨      │    │
│  │  - Imagen del producto                             │    │
│  │  - Descripción                                      │    │
│  │  - Precio                                           │    │
│  │  ┌────────────────────────────────────────────┐    │    │
│  │  │ Selector de cantidad (NUEVO)               │    │    │
│  │  │  [−] | cantidad | [+]                      │    │    │
│  │  └────────────────────────────────────────────┘    │    │
│  │  ┌────────────────────────────────────────────┐    │    │
│  │  │ Botón "Agregar al carrito" (MODIFICADO)    │    │    │
│  │  │ - Con indicador de carga                   │    │    │
│  │  │ - Llama CarritoService                     │    │    │
│  │  └────────────────────────────────────────────┘    │    │
│  └─────────────────┬──────────────────────────────────┘    │
│                    │ (usuario hace clic)                   │
│                    ▼                                        │
│  ┌─────────────────────────────────────────────────────┐    │
│  │         CarritoService (NUEVO) ✨                  │    │
│  │  - agregarProducto(producto, cantidad)             │    │
│  │  - Validación                                       │    │
│  │  - Simulación de servidor (1-2 segundos)           │    │
│  │  - Lógica de carrito                                │    │
│  │  ┌────────────────────────────────────────────┐    │    │
│  │  │ Lista estática: _carrito[]                 │    │    │
│  │  │ Almacena: [CarritoItem, CarritoItem, ...]  │    │    │
│  │  └────────────────────────────────────────────┘    │    │
│  └─────────────────┬──────────────────────────────────┘    │
│                    │                                        │
│                    ▼                                        │
│  ┌─────────────────────────────────────────────────────┐    │
│  │         Resultado (Map<String, dynamic>)           │    │
│  │  ┌─────────────────────────────────────────────┐   │    │
│  │  │ Éxito: {success: true, mensaje: String}     │   │    │
│  │  └─────────────────────────────────────────────┘   │    │
│  │  ┌─────────────────────────────────────────────┐   │    │
│  │  │ Error: {success: false, codigoError: String}│   │    │
│  │  └─────────────────────────────────────────────┘   │    │
│  └─────────────────┬──────────────────────────────────┘    │
│                    │                                        │
│                    ▼                                        │
│  ┌─────────────────────────────────────────────────────┐    │
│  │         Notificación SnackBar (NUEVO)              │    │
│  │  - Verde con ✓ (éxito, 2 segundos)                 │    │
│  │  - Rojo con ✗ (error, 2 segundos)                  │    │
│  │  - Posición flotante                                │    │
│  └─────────────────────────────────────────────────────┘    │
│                                                               │
└──────────────────────────────────────────────────────────────┘
```

---

## 🔄 FLUJO DE OPERACIÓN DETALLADO

```
INICIO: Usuario está en ProductoDetalleScreen
  │
  ├─► Lee cantidad actual (_cantidadSeleccionada)
  │   Ej: "3 unidades"
  │
  └─► Usuario hace clic en "Agregar al carrito"
       │
       ▼
   ┌─────────────────────────────────────┐
   │ _manejarAgregarAlCarrito()          │
   └─────────────────────────────────────┘
       │
       ├─► VALIDACIÓN
       │   if (cantidad <= 0) {
       │     mostrarError("Cantidad inválida")
       │     return
       │   }
       │
       ├─► UI UPDATE #1
       │   setState(() {
       │     _agregandoAlCarrito = true  // Mostrar spinner
       │   })
       │
       ├─► LLAMADA ASÍNCRONA
       │   final resultado = await CarritoService.agregarProducto(
       │     producto: Laptop,
       │     cantidad: 3
       │   )
       │   │
       │   ├─► En CarritoService.agregarProducto():
       │   │   │
       │   │   ├─► VALIDACIÓN
       │   │   │   if (cantidad <= 0) {
       │   │   │     return {success: false, ...}
       │   │   │   }
       │   │   │
       │   │   ├─► DELAY SIMULADO (1-2 segundos)
       │   │   │   await Future.delayed(
       │   │   │     Duration(milliseconds: 1000-1999)
       │   │   │   )
       │   │   │
       │   │   ├─► ERROR SIMULADO (10% chance)
       │   │   │   if (DateTime.now().millisecond % 10 == 0) {
       │   │   │     return {success: false, codigoError: 'ERROR_SERVIDOR'}
       │   │   │   }
       │   │   │
       │   │   ├─► BÚSQUEDA DE PRODUCTO EXISTENTE
       │   │   │   final index = _carrito.indexWhere(
       │   │   │     (item) => item.producto.id == producto.id
       │   │   │   )
       │   │   │
       │   │   ├─► ¿EXISTE EL PRODUCTO?
       │   │   │   │
       │   │   │   ├─► SÍ (index >= 0)
       │   │   │   │   _carrito[index].cantidad += 3
       │   │   │   │   return {
       │   │   │   │     success: true,
       │   │   │   │     mensaje: 'Cantidad actualizada a 5'
       │   │   │   │   }
       │   │   │   │
       │   │   │   └─► NO (index == -1)
       │   │   │       _carrito.add(
       │   │   │         CarritoItem(
       │   │   │           producto: Laptop,
       │   │   │           cantidad: 3
       │   │   │         )
       │   │   │       )
       │   │   │       return {
       │   │   │         success: true,
       │   │   │         mensaje: 'Laptop agregado al carrito'
       │   │   │       }
       │   │   │
       │   │   └─► CATCH (excepciones)
       │   │       return {
       │   │         success: false,
       │   │         codigoError: 'ERROR_NO_CONTROLADO'
       │   │       }
       │   │
       │   └─► Retorna resultado a ProductoDetalleScreen
       │
       ├─► UI UPDATE #2
       │   if (mounted) {
       │     setState(() {
       │       _agregandoAlCarrito = false  // Ocultar spinner
       │     })
       │   }
       │
       ├─► VERIFICAR RESULTADO
       │   if (resultado['success']) {
       │     │
       │     ├─► ÉXITO
       │     │   _mostrarExito(
       │     │     "✓ ${resultado['mensaje']}"
       │     │   )
       │     │   // SnackBar verde por 2 segundos
       │     │
       │     └─► RESETEAR
       │         setState(() {
       │           _cantidadSeleccionada = 1
       │         })
       │   } else {
       │     │
       │     └─► ERROR
       │         _mostrarError(
       │           "✗ ${resultado['mensaje']}"
       │         )
       │         // SnackBar rojo por 2 segundos
       │   }
       │
       └─► FIN: Retorna a ProductoDetalleScreen con UI actualizada
```

---

## 📦 ESTRUCTURA DE DATOS

### Carrito (Lista)
```
CarritoService._carrito = [
  {
    producto: Producto {
      id: '1',
      nombre: 'Laptop Pro',
      precio: 1299.99,
      ...
    },
    cantidad: 3
  },
  {
    producto: Producto {
      id: '2',
      nombre: 'Auriculares',
      precio: 89.99,
      ...
    },
    cantidad: 2
  },
  {
    producto: Producto {
      id: '3',
      nombre: 'Smartwatch',
      precio: 249.99,
      ...
    },
    cantidad: 1
  }
]
```

### Item del Carrito
```dart
CarritoItem {
  producto: Producto,    // Referencia al producto
  cantidad: int,         // Cantidad de unidades
  
  obtenerSubtotal(): double {
    return producto.precio * cantidad
  }
}
```

### Respuesta del Servicio

**Éxito - Nuevo producto:**
```dart
{
  'success': true,
  'mensaje': 'Laptop Pro agregado al carrito',
  'productoNombre': 'Laptop Pro',
  'nuevaCantidad': 3,
}
```

**Éxito - Producto existente:**
```dart
{
  'success': true,
  'mensaje': 'Cantidad actualizada a 5',
  'productoNombre': 'Laptop Pro',
  'nuevaCantidad': 5,
}
```

**Error - Cantidad inválida:**
```dart
{
  'success': false,
  'mensaje': 'La cantidad debe ser mayor a 0',
  'codigoError': 'CANTIDAD_INVALIDA',
}
```

**Error - Servidor:**
```dart
{
  'success': false,
  'mensaje': 'Error al conectar con el servidor. Intenta nuevamente.',
  'codigoError': 'ERROR_SERVIDOR',
}
```

---

## 🎨 INTERFAZ DE USUARIO - ANTES Y DESPUÉS

### ANTES (Original)
```
┌──────────────────────────────────┐
│     Pantalla Detalle             │
│                                  │
│  [Imagen]              [Favorito]│
│            [🛒 Agregar]          │
│                                  │
│  Nombre: Laptop Pro              │
│  Precio: $1,299.99               │
│  Descripción...                  │
│                                  │
│  ┌──────────────────────────────┐│
│  │ Comprar ahora                ││
│  └──────────────────────────────┘│
│                                  │
└──────────────────────────────────┘

Botón: Estático, sin loading
Cantidad: No seleccionable
```

### DESPUÉS (Mejorado)
```
┌──────────────────────────────────┐
│     Pantalla Detalle             │
│                                  │
│  [Imagen]              [Favorito]│
│            [🛒 Agregar / Agregando...]
│                                  │
│  Nombre: Laptop Pro              │
│  Precio: $1,299.99               │
│  Descripción...                  │
│                                  │
│  ┌──────────────────────────────┐│ ← NUEVO
│  │ Cantidad:                    ││
│  │ [−] | 3 | [+]                ││
│  └──────────────────────────────┘│
│                                  │
│  ┌──────────────────────────────┐│ ← MEJORADO
│  │ 🛒 Agregar al carrito        ││
│  └──────────────────────────────┘│
│  ┌──────────────────────────────┐│
│  │ 💚 Comprar ahora             ││
│  └──────────────────────────────┘│
│                                  │
└──────────────────────────────────┘

Botón: Dinámico, muestra spinner
Cantidad: Seleccionable (+/-)
Estado: Feedback visual claro
```

---

## 🧬 CLASE DIAGRAMA

```
┌─────────────────────────┐
│      Producto           │
├─────────────────────────┤
│ - id: String            │
│ - nombre: String        │
│ - descripcion: String   │
│ - precio: double        │
│ - imagenUrl: String     │
│ - categoria: String     │
├─────────────────────────┤
│ + Producto({...})       │
└─────────────────────────┘
         │ (1)
         │ (n)
         ▼
┌─────────────────────────┐
│    CarritoItem          │
├─────────────────────────┤
│ - producto: Producto    │
│ - cantidad: int         │
├─────────────────────────┤
│ + obtenerSubtotal()     │
└─────────────────────────┘
         │
    (1) │ (n)
         │
         ▼
┌─────────────────────────────────┐
│     CarritoService              │
├─────────────────────────────────┤
│ - _carrito: List<CarritoItem>   │
├─────────────────────────────────┤
│ + agregarProducto()    [async]  │
│ + obtenerCarrito()              │
│ + obtenerTotal()                │
│ + obtenerCantidadItems()        │
│ + vaciarCarrito()               │
└─────────────────────────────────┘
         │ (called by)
         │
         ▼
┌─────────────────────────┐
│  ProductoDetalleScreen  │
├─────────────────────────┤
│ - _cantidadSeleccionada │
│ - _agregandoAlCarrito   │
├─────────────────────────┤
│ + _manejarAgregarCarrito│
│ + _mostrarExito()       │
│ + _mostrarError()       │
└─────────────────────────┘
```

---

## ⏱️ TIMELINE DE EJECUCIÓN

```
t=0ms:    Usuario hace clic
          └─► _manejarAgregarAlCarrito() inicia

t=10ms:   Validación realizada
          └─► Cantidad validada ✓

t=15ms:   setState() → _agregandoAlCarrito = true
          └─► Spinner aparece en pantalla

t=20ms:   await CarritoService.agregarProducto() inicia
          └─► Future.delayed() comienza

t=20-1050ms: Simulación de delay del servidor
             └─► Random: 1000-1999 ms

t=1050ms:  Simulación de delay termina
           └─► Check de error aleatorio (10% chance)

t=1055ms:  Búsqueda de producto en carrito
           └─► indexWhere() ejecutado

t=1060ms:  Lógica de carrito
           └─► Si existe: incrementar
               Si no existe: agregar

t=1065ms:  Retorno a ProductoDetalleScreen
           └─► Resultado obtenido

t=1070ms:  setState() → _agregandoAlCarrito = false
           └─► Spinner desaparece

t=1075ms:  Verificar resultado
           └─► Éxito o error

t=1080ms:  Mostrar SnackBar
           └─► Notificación verde o roja

t=1085ms:  setState() → _cantidadSeleccionada = 1
           └─► Cantidad resetea (si éxito)

t=1085-3085ms: SnackBar visible
               └─► Duración: 2 segundos

t=3085ms:  SnackBar desaparece
           └─► Sistema listo para siguiente acción
```

---

## 🔐 VALIDACIONES Y SEGURIDAD

```
Entrada del Usuario
        │
        ▼
┌─────────────────────────────┐
│ VALIDACIÓN 1: Cantidad      │
│ cantidad > 0                │ ✓
│ Error: "Cantidad inválida"  │ ✗
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│ VALIDACIÓN 2: Delay Servidor│
│ Simula latencia realista    │ ✓
│ (1-2 segundos)              │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│ VALIDACIÓN 3: Error Aleatorio
│ 10% probabilidad de error   │ ✓
│ Manejo de excepciones       │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│ VALIDACIÓN 4: Try-Catch     │
│ Captura excepciones         │ ✓
│ Manejo de errores no esperados
└──────────┬──────────────────┘
           │
           ▼
        RESULTADO
```

---

## 📊 CASOS DE FLUJO

### Flujo A: Éxito - Producto Nuevo
```
Usuario agrega "Laptop" (cantidad: 2)
        │
        ├─► Validación ✓
        ├─► Delay 1.5s ✓
        ├─► No hay error ✓
        ├─► Búsqueda → no existe
        ├─► Agregar nuevo item
        │   _carrito.add({Laptop, 2})
        │
        └─► Retorna: {success: true, ...}
            SnackBar verde ✓
```

### Flujo B: Éxito - Producto Duplicado
```
Carrito: [{Laptop, 2}]
Usuario agrega "Laptop" (cantidad: 3)
        │
        ├─► Validación ✓
        ├─► Delay 1.2s ✓
        ├─► No hay error ✓
        ├─► Búsqueda → existe en índice 0
        ├─► Incrementar cantidad
        │   _carrito[0].cantidad = 2 + 3 = 5
        │
        └─► Retorna: {success: true, "Cantidad actualizada a 5", ...}
            SnackBar verde ✓
```

### Flujo C: Error - Cantidad Inválida
```
Usuario intenta agregar cantidad 0
        │
        ├─► Validación ✗ (cantidad <= 0)
        │
        └─► Retorna: {
              success: false,
              mensaje: "La cantidad debe ser mayor a 0",
              codigoError: "CANTIDAD_INVALIDA"
            }
            SnackBar rojo ✗
```

### Flujo D: Error - Servidor Simulado
```
Usuario agrega producto (cantidad: 1)
        │
        ├─► Validación ✓
        ├─► Delay 1.8s ✓
        ├─► Error simulado ✗ (10% chance activado)
        │
        └─► Retorna: {
              success: false,
              mensaje: "Error al conectar con el servidor",
              codigoError: "ERROR_SERVIDOR"
            }
            SnackBar rojo ✗
```

---

## 🎯 PUNTOS CLAVE DE IMPLEMENTACIÓN

| Aspecto | Ubicación | Cómo |
|---------|-----------|------|
| **Validación** | CarritoService línea 26 | `if (cantidad <= 0)` |
| **Delay** | CarritoService línea 36 | `Future.delayed()` |
| **Error Simulado** | CarritoService línea 41 | `DateTime.now().millisecond % 10` |
| **Búsqueda** | CarritoService línea 46 | `_carrito.indexWhere()` |
| **Incremento** | CarritoService línea 52 | `_carrito[index].cantidad +=` |
| **Nuevo Item** | CarritoService línea 59 | `_carrito.add()` |
| **UI Loading** | ProductoDetalleScreen línea 112 | `CircularProgressIndicator` |
| **Cantidad UI** | ProductoDetalleScreen línea 160 | Botones +/- |
| **Notificación Éxito** | ProductoDetalleScreen línea 250 | `SnackBar` verde |
| **Notificación Error** | ProductoDetalleScreen línea 270 | `SnackBar` rojo |

---

**Documento generado:** Diciembre 6, 2025  
**Versión:** 1.0  
**Estado:** ✅ Documentación Completa
