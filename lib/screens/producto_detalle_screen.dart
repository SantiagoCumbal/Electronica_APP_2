import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../services/carrito_service.dart';



class ProductoDetalleScreen extends StatefulWidget {
  final Producto producto;

  const ProductoDetalleScreen({super.key, required this.producto});

  @override
  State<ProductoDetalleScreen> createState() => _ProductoDetalleScreenState();
}

class _ProductoDetalleScreenState extends State<ProductoDetalleScreen> {
  // CAMBIO 19: Variable para controlar si el producto es favorito
  bool esFavorito = false;

  // CAMBIO 20: MOCK - Cantidad seleccionada (1-10 según validación de stock)
  // ESPECIFICACIÓN: "Validar stock disponible (10 unidades max por producto)"
  int _cantidadSeleccionada = 1;

  // CAMBIO 21: Indicador de estado de carga durante agregar al carrito
  // ESPECIFICACIÓN: "Simular delay de 1-2 segundos"
  bool _agregandoAlCarrito = false;

  @override
  Widget build(BuildContext context) {
    final producto = widget.producto;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ------- IMAGEN CON STACK -------
            Stack(
              children: [
                Container(
                  height: 350,
                  width: double.infinity,
                  color: Colors.grey[200],
                  child: Icon(
                    _getIcono(producto.imagenUrl),
                    size: 150,
                    color: Colors.grey[600],
                  ),
                ),

                // Botón atrás
                Positioned(
                  top: 40,
                  left: 20,
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),

                // ❤️ Botón favorito funcionando
                Positioned(
                  top: 40,
                  right: 20,
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      icon: Icon(
                        esFavorito ? Icons.favorite : Icons.favorite_border,
                        color: esFavorito ? Colors.red : Colors.black,
                      ),
                      onPressed: () {
                        setState(() {
                          esFavorito = !esFavorito;
                        });

                        // Notificación
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              esFavorito
                                  ? "Agregado a favoritos ❤️"
                                  : "Eliminado de favoritos",
                            ),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Badge opcional
                Positioned(
                  top: 40,
                  left: 80,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      "-20%",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                // CAMBIO 31: BOTÓN - "Agregar al carrito"
                // ESPECIFICACIÓN: "Agregar producto al carrito"
                // Funcionalidad:
                // - Llama a _manejarAgregarAlCarrito() (FUNCIÓN 4)
                // - Muestra indicador de carga durante la simulación
                // - Se deshabilita mientras se procesa
                // - Mensajes: "Agregar" (normal) o "Agregando..." (en proceso)
                Positioned(
                  bottom: 20,
                  right: 20,
                  child: ElevatedButton.icon(
                    onPressed: _agregandoAlCarrito
                        ? null
                        : _manejarAgregarAlCarrito,
                    icon: _agregandoAlCarrito
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            // ANIMACIÓN: Spinner de carga circular
                            // Indica que está esperando respuesta del servicio mock
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Icon(Icons.add_shopping_cart),
                    label: Text(
                      _agregandoAlCarrito ? "Agregando..." : "Agregar",
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // ------- INFO PRODUCTO -------
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.nombre,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "\$${producto.precio.toStringAsFixed(2)}",
                    style: const TextStyle(
                      color: Colors.green,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    producto.descripcion,
                    style: const TextStyle(fontSize: 16, color: Colors.black87),
                  ),

                  // CAMBIO 27: SECCIÓN - Selector de cantidad
                  // ESPECIFICACIÓN: "Permitir aumentar o disminuir la cantidad"
                  // MOCK: Validación de stock (máx 10 unidades)
                  // - El botón "-" se deshabilita si cantidad = 1
                  // - El botón "+" se deshabilita si cantidad = 10
                  const SizedBox(height: 30),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Cantidad:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            // CAMBIO 28: BOTÓN - Disminuir cantidad (-1)
                            // ESPECIFICACIÓN: "Permitir disminuir la cantidad"
                            // + "Validar que la cantidad no sea menor a 1"
                            // MOCK: Se deshabilita si cantidad = 1
                            IconButton.filled(
                              icon: const Icon(Icons.remove),
                              onPressed: _cantidadSeleccionada > 1
                                  ? () {
                                      setState(() {
                                        _cantidadSeleccionada--;
                                      });
                                    }
                                  : null,
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.blue,
                                disabledBackgroundColor: Colors.grey[300],
                              ),
                            ),
                            const SizedBox(width: 20),
                            // CAMBIO 29: DISPLAY - Muestra cantidad actual (1-10)
                            // MOCK: Rango válido de cantidad
                            Text(
                              _cantidadSeleccionada.toString(),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 20),
                            // CAMBIO 30: BOTÓN - Aumentar cantidad (+1)
                            // ESPECIFICACIÓN: "Permitir aumentar la cantidad"
                            // + "Validar stock disponible (usar stock mock de 10 unidades)"
                            // MOCK: Se deshabilita si cantidad = 10
                            IconButton.filled(
                              icon: const Icon(Icons.add),
                              onPressed: _cantidadSeleccionada < 10
                                  ? () {
                                      setState(() {
                                        _cantidadSeleccionada++;
                                      });
                                    }
                                  : null,
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.blue,
                                disabledBackgroundColor: Colors.grey[300],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _agregandoAlCarrito ? null : _manejarComprar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        "Comprar ahora",
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// FUNCIÓN 4: Maneja la acción "Agregar al carrito"
  /// ESPECIFICACIÓN:
  /// - "Agregar producto al carrito"
  /// - "Debe aceptar un producto y una cantidad"
  /// - "Simular delay de 1-2 segundos"
  /// - "Retornar éxito o error simulado"
  ///
  /// PROCESO:
  /// 1. Validar cantidad seleccionada (1-10)
  /// 2. Mostrar indicador de carga
  /// 3. Llamar a CarritoService.agregarProducto() con SIMULACIÓN:
  ///    - SIMULACIÓN: Delay 1-2 segundos
  ///    - SIMULACIÓN: 20% probabilidad de error (4 tipos)
  /// 4. Mostrar resultado (éxito o error)
  /// 5. Si error: carrito no se modifica, usuario puede reintentar
  ///
  /// MOCK UTILIZADO: CarritoService.agregarProducto()
  /// - Incluye delay artificial (Future.delayed)
  /// - Incluye validación de stock (máx 10)
  /// - Incluye error aleatorio (20% probabilidad)
  Future<void> _manejarAgregarAlCarrito() async {
    final producto = widget.producto;

    // CAMBIO 22: VALIDACIÓN - Verificar cantidad seleccionada
    if (_cantidadSeleccionada <= 0) {
      _mostrarError('Selecciona una cantidad válida');
      return;
    }

    // CAMBIO 23: CAMBIO DE ESTADO - Mostrar indicador de carga
    // ESPECIFICACIÓN: "Simular delay de 1-2 segundos"
    setState(() {
      _agregandoAlCarrito = true;
    });

    // CAMBIO 24: LLAMADA AL SERVICIO MOCK
    // ESPECIFICACIÓN: "Agregar producto al carrito"
    // El servicio automáticamente:
    // - Valida stock (máx 10 unidades)
    // - Simula delay 1-2 segundos
    // - Simula error 20% (Stock insuficiente, Conexión, No disponible, Sesión expirada)
    final resultado = await CarritoService.agregarProducto(
      producto,
      cantidad: _cantidadSeleccionada,
    );

    // CAMBIO 25: OCULTAR INDICADOR DE CARGA
    if (mounted) {
      setState(() {
        _agregandoAlCarrito = false;
      });

      // CAMBIO 26: MANEJO DE RESULTADO
      // ESPECIFICACIÓN: "Retornar éxito o error simulado"
      if (resultado['success'] as bool) {
        // CASO: Éxito
        _mostrarExito(resultado['mensaje'] as String);
        // Resetear cantidad para próxima compra
        setState(() {
          _cantidadSeleccionada = 1;
        });
      } else {
        // CASO: Error simulado
        // ESPECIFICACIÓN: "No modificar el carrito"
        // El servicio no modifica el carrito si hay error,
        // permitiendo que el usuario reintente
        _mostrarError(resultado['mensaje'] as String);
      }
    }
  }

  /// FUNCIÓN: Maneja el clic en "Comprar ahora"
  /// Llamada rápida a agregar al carrito
  Future<void> _manejarComprar() async {
    await _manejarAgregarAlCarrito();
  }

  /// FUNCIÓN: Muestra notificación de éxito con SnackBar
  /// ESPECIFICACIÓN: "Mostrar SnackBar con el mensaje"
  void _mostrarExito(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(mensaje, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // FUNCIÓN: Muestra notificación de error con SnackBar
  // ESPECIFICACIÓN: "Mostrar SnackBar con el mensaje de error"
  // + "Permitir al usuario reintentar"
  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(mensaje, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  IconData _getIcono(String tipo) {
    switch (tipo) {
      case 'laptop':
        return Icons.laptop;
      case 'headphones':
        return Icons.headphones;
      case 'watch':
        return Icons.watch;
      case 'camera':
        return Icons.camera_alt;
      case 'keyboard':
        return Icons.keyboard;
      case 'mouse':
        return Icons.mouse;
      default:
        return Icons.shopping_bag;
    }
  }
}
