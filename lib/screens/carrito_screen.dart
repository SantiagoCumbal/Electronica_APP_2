import 'package:flutter/material.dart';
import '../models/carrito_item.dart';
import '../services/carrito_service.dart';



class CarritoScreen extends StatefulWidget {
  const CarritoScreen({super.key});

  @override
  State<CarritoScreen> createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen>
    with AutomaticKeepAliveClientMixin {

  bool _cargando = false;


  List<CarritoItem> _items = [];

  
  Map<String, dynamic>? _totales;

  @override
  // CAMBIO 2: Implementar wantKeepAlive = true para mantener estado
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // CAMBIO 4: Cargar carrito al inicializar la pantalla (REFRESH INICIAL)
    _cargarCarrito();
  }


  void _cargarCarrito() {

    final items = CarritoService.obtenerCarrito();


    final totales = CarritoService.calcularTotales();

    // ACTUALIZACIÓN: Actualizar estado de la pantalla
    setState(() {
      _items = items;
      _totales = totales;
    });

    // DEBUG: Verificar que los datos se cargaron correctamente
    debugPrint(
      '📦 CARRITO ACTUALIZADO: ${_items.length} items, Total: \$${_totales?['total'].toStringAsFixed(2) ?? '0.00'}',
    );
  }


  Future<void> _refrescarCarrito() async {

    await Future.delayed(const Duration(milliseconds: 500));

    _cargarCarrito();

    // DEBUG
    debugPrint('🔄 CARRITO REFRESCADO MANUALMENTE');
  }


  Future<void> _eliminarProducto(String idProducto) async {
    setState(() => _cargando = true);


    final resultado = await CarritoService.eliminarProducto(idProducto);

    setState(() => _cargando = false);

    if (resultado['success']) {
      _mostrarExito(resultado['mensaje']);

      _cargarCarrito();
    } else {
  
      _mostrarError(resultado['mensaje']);
    }
  }


  Future<void> _actualizarCantidad(String idProducto, int nuevaCantidad) async {
    setState(() => _cargando = true);

    // SIMULACIÓN: Llamada al servicio con delay y error (20%)
    final resultado = await CarritoService.actualizarCantidad(
      idProducto,
      nuevaCantidad,
    );

    setState(() => _cargando = false);

    if (resultado['success']) {
      _mostrarExito(resultado['mensaje']);
      // CAMBIO 7: Recargar carrito después de actualizar (REFRESH)
      _cargarCarrito();
    } else {
      _mostrarError(resultado['mensaje']);
    }
  }

  /// FUNCIÓN 3: Vacía completamente el carrito
  /// ESPECIFICACIÓN: "Vaciar carrito completo - Eliminar todos los productos"
  /// + "Simular confirmación de operación"
  ///
  /// Comportamiento:
  /// 1. Mostrar diálogo de confirmación al usuario
  /// 2. Si confirma: llamar al servicio (con delay 1-2s)
  /// 3. Si error: mostrar mensaje (permite reintentar)
  /// 4. Si éxito: limpiar pantalla
  Future<void> _vaciarCarrito() async {
    // ESPECIFICACIÓN: "Simular confirmación de operación"
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vaciar carrito'),
        content: const Text(
          '¿Estás seguro de que deseas eliminar todos los productos?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Vaciar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    setState(() => _cargando = true);

    // SIMULACIÓN: Llamada al servicio (delay + error 20%)
    final resultado = await CarritoService.vaciarCarrito();

    setState(() => _cargando = false);

    if (resultado['success']) {
      _mostrarExito(resultado['mensaje']);
      // CAMBIO 8: Recargar carrito (ahora vacío) - REFRESH
      _cargarCarrito();
    } else {
      _mostrarError(resultado['mensaje']);
    }
  }


  void _mostrarExito(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Requerido para AutomaticKeepAliveClientMixin

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Carrito'),
        actions: [
          // CAMBIO 9: Botón para vaciar carrito (solo si hay items)
          // ESPECIFICACIÓN: "Permitir aumentar o disminuir la cantidad"
          if (_items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: 'Vaciar carrito',
              onPressed: _cargando ? null : _vaciarCarrito,
            ),
        ],
      ),
      // CAMBIO 11: RefreshIndicator para implementar pull-to-refresh
      // Especificación: "un recargador manual ya sabes al bajar la pagina
      // o mover el dedo, lo tipico de una app"
      body: RefreshIndicator(
        onRefresh: _refrescarCarrito,
        child: _cargando
            ? const Center(child: CircularProgressIndicator())
            : _items.isEmpty
            ? _construirCarritoVacio()
            : _construirCarritoConItems(),
      ),
    );
  }

  /// WIDGET: Muestra mensaje cuando el carrito está vacío
  /// ESPECIFICACIÓN: "Mostrar pantalla vacía cuando carrito sin productos"
  Widget _construirCarritoVacio() {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 100,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Tu carrito está vacío',
              style: TextStyle(
                fontSize: 20,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Agrega productos para comenzar',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
            const SizedBox(height: 24),
            // CAMBIO 12: Indicación sobre cómo refrescar
            Text(
              '💡 Desliza hacia abajo para refrescar',
              style: TextStyle(fontSize: 12, color: Colors.grey[400]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// WIDGET: Muestra lista de items + sección de totales
  /// Estructura:
  /// 1. Lista scrollable de items
  /// 2. Sección fija de totales (con desglose)
  Widget _construirCarritoConItems() {
    return Column(
      children: [
        // CAMBIO 13: Lista de items del carrito dentro de RefreshIndicator
        // ESPECIFICACIÓN: "Mostrar lista de productos con sus cantidades"
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            physics:
                const AlwaysScrollableScrollPhysics(), // Permite pull-to-refresh
            itemCount: _items.length,
            itemBuilder: (context, index) {
              return _construirItemCard(_items[index]);
            },
          ),
        ),
        // CAMBIO 12: Sección de totales (fija al fondo)
        // ESPECIFICACIÓN: "Mostrar Subtotal, Descuento 10% si >$100, Impuestos 12%, Total"
        _construirSeccionTotales(),
      ],
    );
  }

  /// WIDGET: Card individual para cada item del carrito
  /// CAMBIO 13: Muestra: imagen, nombre, precio, cantidad (+/-), subtotal, eliminar
  /// ESPECIFICACIÓN: "Mostrar con cantidades, permitir aumentar/disminuir"
  Widget _construirItemCard(CarritoItem item) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGEN: Miniatura del producto
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  item.producto.imagenUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.image_not_supported,
                      size: 40,
                      color: Colors.grey[400],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            // INFORMACIÓN: Nombre, precio y controles
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.producto.nombre,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$${item.producto.precio.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // CAMBIO 14: Controles de cantidad (+/- botones)
                  // ESPECIFICACIÓN: "Permitir aumentar o disminuir la cantidad"
                  // MOCK: Stock máximo 10 unidades (botones deshabilitados si = 10)
                  Row(
                    children: [
                      // BOTÓN: Disminuir cantidad (-1)
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        iconSize: 28,
                        color: item.cantidad > 1 ? Colors.blue : Colors.grey,
                        onPressed: _cargando || item.cantidad <= 1
                            ? null
                            : () => _actualizarCantidad(
                                item.producto.id,
                                item.cantidad - 1,
                              ),
                      ),
                      // CANTIDAD: Muestra cantidad actual (1-10)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${item.cantidad}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      // BOTÓN: Aumentar cantidad (+1)
                      // MOCK: Deshabilitado si cantidad = 10 (stock máximo)
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        iconSize: 28,
                        color: item.cantidad < 10 ? Colors.blue : Colors.grey,
                        onPressed: _cargando || item.cantidad >= 10
                            ? null
                            : () => _actualizarCantidad(
                                item.producto.id,
                                item.cantidad + 1,
                              ),
                      ),
                      const Spacer(),
                      // SUBTOTAL: Precio × Cantidad
                      // ESPECIFICACIÓN: "Subtotal (suma de precio × cantidad)"
                      Text(
                        '\$${item.obtenerSubtotal().toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // BOTÓN: Eliminar producto (FUNCIÓN 1)
            // ESPECIFICACIÓN: "Eliminar producto del carrito"
            IconButton(
              icon: const Icon(Icons.delete_outline),
              color: Colors.red,
              onPressed: _cargando
                  ? null
                  : () => _eliminarProducto(item.producto.id),
              tooltip: 'Eliminar',
            ),
          ],
        ),
      ),
    );
  }

  /// WIDGET: Sección de totales con desglose completo
  /// CAMBIO 15: Implementa MOCK 8 - Cálculo de totales
  /// ESPECIFICACIÓN:
  /// - Subtotal: suma de (precio × cantidad)
  /// - Descuento: 10% si subtotal > $100
  /// - Impuestos: 12% sobre subtotal
  /// - Total: subtotal - descuento + impuestos
  ///
  /// FÓRMULA IMPLEMENTADA:
  /// total = subtotal - (10% si subtotal > 100, sino 0) + (12% de subtotal)
  Widget _construirSeccionTotales() {
    if (_totales == null) return const SizedBox.shrink();

    final subtotal = _totales!['subtotal'];
    final descuento = _totales!['descuento'];
    final impuestos = _totales!['impuestos'];
    final total = _totales!['total'];

    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // CAMBIO 16: Mostrar línea de Subtotal
          _construirFilaTotales('Subtotal:', subtotal, esNegrita: false),
          if (descuento > 0) ...[
            const SizedBox(height: 4),
            // CAMBIO 17: Mostrar línea de Descuento (solo si aplica)
            // MOCK: Se aplica si subtotal > $100 (especificación)
            _construirFilaTotales(
              'Descuento (10%):',
              -descuento,
              esNegrita: false,
              color: Colors.green,
            ),
          ],
          const SizedBox(height: 4),
          // CAMBIO 18: Mostrar línea de Impuestos (12% siempre)
          // ESPECIFICACIÓN: "Impuestos (12% sobre el subtotal)"
          _construirFilaTotales(
            'Impuestos (12%):',
            impuestos,
            esNegrita: false,
          ),
          const Divider(height: 16),
          // TOTAL FINAL
          _construirFilaTotales('Total:', total, esNegrita: true, fontSize: 20),
          const SizedBox(height: 12),
          // BOTÓN: Proceder al pago (simulado)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _cargando ? null : _simularPago,
              icon: const Icon(Icons.payment),
              label: const Text(
                'Proceder al pago',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// WIDGET: Fila de totales (label + valor)
  Widget _construirFilaTotales(
    String label,
    double valor, {
    bool esNegrita = false,
    double fontSize = 16,
    Color? color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: esNegrita ? FontWeight.bold : FontWeight.normal,
            color: color,
          ),
        ),
        Text(
          '\$${valor.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: esNegrita ? FontWeight.bold : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  /// FUNCIÓN: Simula el proceso de pago
  /// COMPORTAMIENTO: Muestra diálogo de éxito y vacía el carrito
  Future<void> _simularPago() async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 8),
            Text('¡Pago exitoso!'),
          ],
        ),
        content: Text(
          'Tu compra por \$${_totales!['total'].toStringAsFixed(2)} ha sido procesada correctamente.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );

    // LIMPIEZA: Vaciar carrito después del pago
    final resultado = await CarritoService.vaciarCarrito();
    if (resultado['success']) {
      _cargarCarrito();
    }
  }
}
