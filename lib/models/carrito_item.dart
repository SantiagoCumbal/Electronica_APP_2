import 'producto.dart';

/// MODELO: Representa un item en el carrito de compras
/// Contiene un producto y su cantidad en el carrito
class CarritoItem {
  final Producto producto;
  int cantidad;

  CarritoItem({required this.producto, required this.cantidad});

  /// Calcula el subtotal del item (precio × cantidad)
  double obtenerSubtotal() {
    return producto.precio * cantidad;
  }
}
