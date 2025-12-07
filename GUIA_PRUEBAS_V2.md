# 🧪 GUÍA DE PRUEBAS - CARRITO V2.0

**Versión:** 2.0  
**Fecha:** Diciembre 6, 2025

---

## ✅ LISTA DE VERIFICACIÓN

Marca cada prueba cuando la completes:

### Agregar Producto
- [ ] Agregar cantidad válida (1-5) → Éxito
- [ ] Agregar cantidad 0 → Error CANTIDAD_INVALIDA
- [ ] Agregar cantidad > 10 → Error STOCK_INSUFICIENTE
- [ ] Agregar producto existente → Incrementa cantidad
- [ ] Agregar múltiples productos diferentes → 2+ items en carrito

### Eliminar Producto
- [ ] Eliminar producto existente → Éxito
- [ ] Eliminar producto inexistente → Error PRODUCTO_NO_ENCONTRADO
- [ ] Carrito se actualiza después de eliminar
- [ ] Cantidad de items disminuye

### Actualizar Cantidad
- [ ] Aumentar cantidad válida → Éxito
- [ ] Disminuir cantidad válida → Éxito
- [ ] Actualizar a 0 → Error CANTIDAD_INVALIDA
- [ ] Actualizar a -5 → Error CANTIDAD_INVALIDA
- [ ] Actualizar a 15 → Error STOCK_INSUFICIENTE
- [ ] Actualizar a 10 (máximo) → Éxito

### Obtener Carrito
- [ ] Lista correcta de items
- [ ] Cada item tiene: producto, cantidad, subtotal
- [ ] Cantidad total correcta
- [ ] Retorna copia (no original)

### Vaciar Carrito
- [ ] Vaciar carrito con items → Éxito
- [ ] Vaciar carrito vacío → Error CARRITO_VACIO
- [ ] Cantidad de items = 0 después
- [ ] Mensaje muestra cantidad removida

### Calcular Totales
- [ ] Subtotal correcto (suma de precios × cantidad)
- [ ] Descuento = 0 si subtotal <= $100
- [ ] Descuento = 10% si subtotal > $100
- [ ] Impuestos = 12% del subtotal
- [ ] Total = subtotal - descuento + impuestos

### Errores Aleatorios (20%)
- [ ] "Stock insuficiente" ocurre ocasionalmente
- [ ] "Error de conexión" ocurre ocasionalmente
- [ ] "Producto no disponible" ocurre ocasionalmente
- [ ] "Sesión expirada" ocurre ocasionalmente
- [ ] Carrito no cambia cuando hay error
- [ ] Usuario puede reintentar después de error

### Delay Simulado
- [ ] Cada operación tarda 1-2 segundos
- [ ] Se puede ver spinner de carga (si implementado)
- [ ] Es consistente en todas las operaciones async

---

## 🎮 PRUEBAS PRÁCTICAS

### Prueba 1: Flujo básico
```
1. Agregar: Laptop × 1
2. Ver carrito → "1 item"
3. Obtener carrito → {Laptop × 1}
4. Eliminar: Laptop
5. Ver carrito → "0 items"
✓ Esperado: Todo funciona
```

### Prueba 2: Stock máximo
```
1. Agregar: Mouse × 8
2. Agregar: Mouse × 3
   → Error: "Stock insuficiente"
3. Agregar: Mouse × 2
   → Éxito: "Cantidad actualizada a 10"
4. Agregar: Mouse × 1
   → Error: "Stock insuficiente"
✓ Esperado: Stock máximo de 10
```

### Prueba 3: Actualizar cantidad
```
1. Agregar: Auriculares × 2
2. Actualizar: Auriculares → 5
3. Actualizar: Auriculares → 3
4. Actualizar: Auriculares → 0
   → Error: "La cantidad debe ser al menos 1"
5. Obtener carrito → {Auriculares × 3}
✓ Esperado: Cantidad = 3 (no cambió)
```

### Prueba 4: Cálculo de totales
```
Carrito: Laptop × 1 ($1000) + Auriculares × 1 ($100)
1. Subtotal = $1100
2. Descuento (10%) = $110
3. Impuestos (12% de 1100) = $132
4. Total = 1100 - 110 + 132 = $1122
✓ Verifica: calcularTotales() retorna esto
```

### Prueba 5: Descuento solo aplica si > $100
```
Caso A: Subtotal = $50
→ Descuento = $0
→ Total = 50 + 6 = $56

Caso B: Subtotal = $150
→ Descuento = $15
→ Total = 150 - 15 + 18 = $153
✓ Verifica: Descuento solo en B
```

### Prueba 6: Errores aleatorios
```
Intenta 5-10 veces: Agregar producto
Resultado esperado:
- 4-5 veces: Éxito
- 1-2 veces: Error aleatorio
Tipos: Stock, Conexión, No disponible, Sesión
✓ Espera: ~20% de errores
```

### Prueba 7: Reintentar después de error
```
1. Agregar producto
   → Error aleatorio: "Conexión"
   → Carrito NO cambia
2. Agregar MISMO producto NUEVAMENTE
   → Éxito: "Agregado al carrito"
✓ Esperado: Funciona después del error
```

### Prueba 8: Múltiples productos
```
1. Agregar: Laptop × 2
2. Agregar: Auriculares × 3
3. Agregar: Mouse × 1
4. Agregar: Teclado × 2
5. Obtener carrito:
   → items.length = 4 (4 productos distintos)
   → Cantidad total = 2+3+1+2 = 8 unidades
6. Calcular totales:
   → Subtotal = (1000×2) + (100×3) + (50×1) + (80×2) = 2310
   → Descuento = 231 (10%)
   → Impuestos = 277.2 (12%)
   → Total = 2310 - 231 + 277.2 = 2356.2
✓ Verifica: Todos los cálculos
```

### Prueba 9: Vaciar carrito
```
1. Agregar 3 productos diferentes
2. Obtener carrito → 3 items
3. Vaciar carrito
   → Éxito: "Carrito vaciado (3 productos removidos)"
4. Obtener carrito → 0 items
5. Vaciar de nuevo
   → Error: "El carrito ya está vacío"
✓ Esperado: Vacío correctamente
```

### Prueba 10: Eliminar y recalcular
```
1. Agregar: Laptop × 1 ($1000)
2. Agregar: Auriculares × 1 ($100)
   Totales: Subtotal=$1100, Descuento=$110, Total=$1122
3. Eliminar: Auriculares
   Totales: Subtotal=$1000, Descuento=$0, Total=$1120
4. Obtener carrito → {Laptop × 1}
✓ Verifica: Totales se recalculan
```

---

## 📊 TABLA DE ERRORES ESPERADOS

| Acción | Parámetro | Resultado |
|--------|-----------|-----------|
| Agregar | cantidad = 0 | ✗ CANTIDAD_INVALIDA |
| Agregar | cantidad = 15 | ✗ STOCK_INSUFICIENTE |
| Actualizar | cantidad = 0 | ✗ CANTIDAD_INVALIDA |
| Actualizar | cantidad = 11 | ✗ STOCK_INSUFICIENTE |
| Eliminar | producto inexistente | ✗ PRODUCTO_NO_ENCONTRADO |
| Vaciar | carrito vacío | ✗ CARRITO_VACIO |
| Cualquiera | 20% chance | ✗ ERROR ALEATORIO |

---

## 🐛 DEBUGGING

### Si una prueba falla:

**Problema: Stock máximo no funciona**
- Verificar: `STOCK_MAXIMO_POR_PRODUCTO = 10`
- Verificar: Validación en `agregarProducto()` línea 60
- Verificar: Validación en `actualizarCantidad()` línea 220

**Problema: Errores no ocurren (20%)**
- Verificar: `PROBABILIDAD_ERROR = 5` (1 de 5 = 20%)
- Verificar: `_generarErrorAleatorio()` línea 387
- Nota: Puede ser raro verlos, intenta varias veces

**Problema: Totales incorrectos**
- Verificar: Fórmula en `calcularTotales()` línea 338
- Verificar: `DESCUENTO_PORCENTAJE = 0.10`
- Verificar: `IMPUESTO_PORCENTAJE = 0.12`
- Verificar: Orden: subtotal - descuento + impuestos

**Problema: Carrito cambia aunque hay error**
- Verificar: Error retornado antes de `_carrito.add()`
- Verificar: No hay `.removeAt()` antes del error
- Verificar: Return ejecutado inmediatamente

---

## 📈 RESULTADOS ESPERADOS

### Estadísticas Normales
- **Éxito:** 80% de operaciones
- **Error simulado:** 20% de operaciones
- **Delay:** 1-2 segundos por operación async
- **Stock máximo:** 10 unidades por producto
- **Descuento:** Aplica si subtotal > $100
- **Impuestos:** Siempre 12% del subtotal

### Cuando Todo Funciona
```
✓ Agregar/Eliminar/Actualizar
✓ Validaciones funcionan
✓ Errores ocurren al azar
✓ Carrito se actualiza correctamente
✓ Totales se calculan bien
✓ Delay es perceptible
✓ Mensajes son claros
```

---

## 🎯 CASOS EDGE (Límites)

### Caso 1: Stock exactamente máximo
```
Agregar: Producto × 10
→ Éxito ✓

Agregar: Producto × 1 (más)
→ Error ✗
```

### Caso 2: Cantidad exactamente 1 (mínimo)
```
Actualizar: Producto → 1
→ Éxito ✓

Actualizar: Producto → 0
→ Error ✗
```

### Caso 3: Descuento exactamente en límite
```
Subtotal = $100.00
→ Descuento = $0 (no aplica)

Subtotal = $100.01
→ Descuento = $10.001 (aplica)
```

### Caso 4: Carrito con 1 item
```
Vaciar: carrito
→ Éxito ✓ (1 eliminado)

Vaciar: carrito
→ Error ✗ (ya está vacío)
```

---

## 📋 REPORTE DE PRUEBA

Usa esto para documentar tus pruebas:

```
PRUEBA: [Nombre]
FECHA: [Fecha]
VERSIÓN: 2.0

PASOS:
1. [Paso 1]
2. [Paso 2]
3. [Paso 3]

RESULTADO ESPERADO:
[Qué debe ocurrir]

RESULTADO ACTUAL:
[Qué ocurrió]

ESTADO:
☐ Pasó
☐ Falló
☐ Parcialmente

OBSERVACIONES:
[Notas adicionales]
```

---

## ✅ CHECKLIST FINAL

Antes de dar por completado:

- [ ] Todas las funciones prueban con éxito
- [ ] Validaciones rechazan entrada inválida
- [ ] Stock máximo se enforce
- [ ] Errores ocurren ~20% del tiempo
- [ ] Carrito NO cambia en errores
- [ ] Totales se calculan correctamente
- [ ] Descuento solo si > $100
- [ ] Impuestos siempre 12%
- [ ] Delay 1-2 segundos funciona
- [ ] Mensajes de error son claros
- [ ] Usuario puede reintentar

---

**¡Todas las pruebas completadas! ✅**

**Estado:** Listo para producción

---

Versión: 2.0  
Fecha: Diciembre 6, 2025
