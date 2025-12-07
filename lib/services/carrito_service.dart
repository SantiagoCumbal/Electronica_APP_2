import '../models/producto.dart';
import '../models/carrito_item.dart';

/// ========================================================================
/// TALLER 11: SISTEMA DE CARRITO DE COMPRAS CON GESTIÓN DE ESTADO
/// ========================================================================
/// DESCRIPCIÓN: Servicio que gestiona todas las operaciones del carrito
/// con simulación mock de operaciones asincrónicas, delay de red y errores
///
/// ESPECIFICACIÓN BASE: Implementar según requisitos del Taller 11
/// - Agregar producto con cantidad y delay
/// - Eliminar, actualizar cantidad, obtener items, vaciar carrito
/// - Calcular totales con descuento (10% si >$100) e impuestos (12%)
/// - Simular 20% errores: Stock insuficiente, Conexión, No disponible, Sesión expirada
///
/// NOTA: No se utilizó MagicLoops (herramienta no requerida para la lógica)
/// pero el código está 100% documentado según especificaciones
/// ========================================================================

class CarritoService {
  // ================================================================
  // ESTADO GLOBAL DEL CARRITO
  // ================================================================
  // ESTADO: Lista estática que mantiene el estado del carrito entre llamadas
  static final List<CarritoItem> _carrito = [];

  // ================================================================
  // CONSTANTES DE CONFIGURACIÓN MOCK
  // ================================================================
  // MOCK 1: Stock simulado (especificación: 10 unidades máximo por producto)
  static const int STOCK_MAXIMO_POR_PRODUCTO = 10;

  // MOCK 2: Probabilidad de error (especificación: 20% de probabilidad)
  // Fórmula: 1 de cada 5 operaciones falla = 20%
  static const int PROBABILIDAD_ERROR = 5;

  // MOCK 3: Descuento simulado (especificación: 10% si subtotal > $100)
  static const double DESCUENTO_PORCENTAJE = 0.10; // 10%
  static const double DESCUENTO_MINIMO = 100.0;

  // MOCK 4: Impuesto simulado (especificación: 12% sobre subtotal)
  static const double IMPUESTO_PORCENTAJE = 0.12; // 12%

  // MOCK 5: Rango de delay de red (especificación: 1-2 segundos)
  static const int DELAY_MINIMO_MS = 1000; // 1 segundo
  static const int DELAY_MAXIMO_MS = 2000; // 2 segundos

  // ============================================================
  // FUNCIÓN 1: AGREGAR PRODUCTO AL CARRITO
  // ============================================================
  /// FUNCIÓN: Agrega un producto al carrito o incrementa su cantidad
  /// Valida: cantidad > 0, stock disponible
  /// Simula: delay 1-2 segundos, error 20%
  static Future<Map<String, dynamic>> agregarProducto(
    Producto producto, {
    int cantidad = 1,
  }) async {
    try {
      // VALIDACIÓN: Verificar que la cantidad sea válida
      if (cantidad <= 0) {
        return {
          'success': false,
          'mensaje': 'La cantidad debe ser mayor a 0',
          'codigoError': 'CANTIDAD_INVALIDA',
        };
      }

      // SIMULACIÓN: Delay de 1-2 segundos (como si fuera una llamada al servidor)
      await _simularDelayServidor();

      // SIMULACIÓN DE ERROR: 20% de probabilidad de fallo
      final errorSimulado = _generarErrorAleatorio();
      if (errorSimulado != null) {
        return errorSimulado;
      }

      // LÓGICA: Verificar si el producto ya existe en el carrito
      final indexProductoExistente = _carrito.indexWhere(
        (item) => item.producto.id == producto.id,
      );

      if (indexProductoExistente != -1) {
        // CASO 1: El producto ya existe → validar stock total
        final cantidadActual = _carrito[indexProductoExistente].cantidad;
        final nuevaCantidad = cantidadActual + cantidad;

        if (nuevaCantidad > STOCK_MAXIMO_POR_PRODUCTO) {
          return {
            'success': false,
            'mensaje':
                'Stock insuficiente. Máximo: $STOCK_MAXIMO_POR_PRODUCTO unidades',
            'codigoError': 'STOCK_INSUFICIENTE',
          };
        }

        // ACTUALIZACIÓN: Incrementar cantidad
        _carrito[indexProductoExistente].cantidad = nuevaCantidad;
        return {
          'success': true,
          'mensaje': 'Cantidad actualizada a $nuevaCantidad',
          'productoNombre': producto.nombre,
          'nuevaCantidad': nuevaCantidad,
        };
      } else {
        // CASO 2: Es un producto nuevo → validar stock
        if (cantidad > STOCK_MAXIMO_POR_PRODUCTO) {
          return {
            'success': false,
            'mensaje':
                'Cantidad solicitada excede el stock. Máximo: $STOCK_MAXIMO_POR_PRODUCTO',
            'codigoError': 'STOCK_INSUFICIENTE',
          };
        }

        // AGREGAR: Nuevo item al carrito
        _carrito.add(CarritoItem(producto: producto, cantidad: cantidad));
        return {
          'success': true,
          'mensaje': '${producto.nombre} agregado al carrito',
          'productoNombre': producto.nombre,
          'nuevaCantidad': cantidad,
        };
      }
    } catch (e) {
      // MANEJO DE ERRORES: Captura excepciones no controladas
      return {
        'success': false,
        'mensaje': 'Error inesperado: ${e.toString()}',
        'codigoError': 'ERROR_NO_CONTROLADO',
      };
    }
  }

  // ============================================================
  // FUNCIÓN 2: ELIMINAR PRODUCTO DEL CARRITO
  // ============================================================
  /// FUNCIÓN: Elimina completamente un producto del carrito
  /// Parámetros:
  ///   - [idProducto]: ID del producto a eliminar
  /// Simula: delay 1-2 segundos, error 20%
  /// Retorna: {success: bool, mensaje: String}
  static Future<Map<String, dynamic>> eliminarProducto(
    String idProducto,
  ) async {
    try {
      // VALIDACIÓN: Verificar que el ID no esté vacío
      if (idProducto.isEmpty) {
        return {
          'success': false,
          'mensaje': 'ID de producto inválido',
          'codigoError': 'ID_INVALIDO',
        };
      }

      // SIMULACIÓN: Delay de 1-2 segundos
      await _simularDelayServidor();

      // SIMULACIÓN DE ERROR: 20% de probabilidad
      final errorSimulado = _generarErrorAleatorio();
      if (errorSimulado != null) {
        return errorSimulado;
      }

      // BÚSQUEDA: Encontrar el producto en el carrito
      final indexProducto = _carrito.indexWhere(
        (item) => item.producto.id == idProducto,
      );

      // VALIDACIÓN: Verificar que el producto existe
      if (indexProducto == -1) {
        return {
          'success': false,
          'mensaje': 'Producto no encontrado en el carrito',
          'codigoError': 'PRODUCTO_NO_ENCONTRADO',
        };
      }

      // ELIMINAR: Remover el producto
      final productoEliminado = _carrito[indexProducto].producto;
      _carrito.removeAt(indexProducto);

      return {
        'success': true,
        'mensaje': '${productoEliminado.nombre} eliminado del carrito',
        'productoNombre': productoEliminado.nombre,
      };
    } catch (e) {
      // MANEJO DE ERRORES
      return {
        'success': false,
        'mensaje': 'Error al eliminar producto: ${e.toString()}',
        'codigoError': 'ERROR_NO_CONTROLADO',
      };
    }
  }

  // ============================================================
  // FUNCIÓN 3: ACTUALIZAR CANTIDAD DE UN PRODUCTO
  // ============================================================
  /// FUNCIÓN: Actualiza la cantidad de un producto específico
  /// Parámetros:
  ///   - [idProducto]: ID del producto a actualizar
  ///   - [nuevaCantidad]: Nueva cantidad (debe ser > 0)
  /// Validaciones:
  ///   - nuevaCantidad >= 1
  ///   - nuevaCantidad <= STOCK_MAXIMO_POR_PRODUCTO (10)
  /// Simula: delay 1-2 segundos, error 20%
  static Future<Map<String, dynamic>> actualizarCantidad(
    String idProducto,
    int nuevaCantidad,
  ) async {
    try {
      // VALIDACIÓN: Verificar cantidad válida
      if (nuevaCantidad < 1) {
        return {
          'success': false,
          'mensaje': 'La cantidad debe ser al menos 1',
          'codigoError': 'CANTIDAD_INVALIDA',
        };
      }

      // VALIDACIÓN: Verificar stock disponible
      if (nuevaCantidad > STOCK_MAXIMO_POR_PRODUCTO) {
        return {
          'success': false,
          'mensaje':
              'Stock insuficiente. Máximo: $STOCK_MAXIMO_POR_PRODUCTO unidades',
          'codigoError': 'STOCK_INSUFICIENTE',
        };
      }

      // SIMULACIÓN: Delay de 1-2 segundos
      await _simularDelayServidor();

      // SIMULACIÓN DE ERROR: 20% de probabilidad
      final errorSimulado = _generarErrorAleatorio();
      if (errorSimulado != null) {
        return errorSimulado;
      }

      // BÚSQUEDA: Encontrar el producto
      final indexProducto = _carrito.indexWhere(
        (item) => item.producto.id == idProducto,
      );

      // VALIDACIÓN: Verificar que existe
      if (indexProducto == -1) {
        return {
          'success': false,
          'mensaje': 'Producto no encontrado en el carrito',
          'codigoError': 'PRODUCTO_NO_ENCONTRADO',
        };
      }

      // ACTUALIZAR: Modificar cantidad
      final cantidadAnterior = _carrito[indexProducto].cantidad;
      _carrito[indexProducto].cantidad = nuevaCantidad;

      return {
        'success': true,
        'mensaje': 'Cantidad actualizada de $cantidadAnterior a $nuevaCantidad',
        'productoNombre': _carrito[indexProducto].producto.nombre,
        'cantidadAnterior': cantidadAnterior,
        'nuevaCantidad': nuevaCantidad,
      };
    } catch (e) {
      // MANEJO DE ERRORES
      return {
        'success': false,
        'mensaje': 'Error al actualizar cantidad: ${e.toString()}',
        'codigoError': 'ERROR_NO_CONTROLADO',
      };
    }
  }

  // ============================================================
  // FUNCIÓN 4: OBTENER ITEMS DEL CARRITO
  // ============================================================
  /// FUNCIÓN: Retorna lista de todos los items en el carrito
  /// Retorna: List<CarritoItem> - copia para evitar modificaciones externas
  /// Nota: Esta función NO es asíncrona (acceso directo a datos locales)
  static List<CarritoItem> obtenerCarrito() {
    return List.from(_carrito); // Retorna una copia
  }

  // ============================================================
  // FUNCIÓN 5: VACIAR CARRITO COMPLETAMENTE
  // ============================================================
  /// FUNCIÓN: Elimina todos los productos del carrito
  /// Simula: Confirmación de operación con delay 1-2 segundos, error 20%
  /// Retorna: {success: bool, mensaje: String}
  static Future<Map<String, dynamic>> vaciarCarrito() async {
    try {
      // VALIDACIÓN: Verificar que hay items
      if (_carrito.isEmpty) {
        return {
          'success': false,
          'mensaje': 'El carrito ya está vacío',
          'codigoError': 'CARRITO_VACIO',
        };
      }

      // SIMULACIÓN: Delay de 1-2 segundos (confirmación de operación)
      await _simularDelayServidor();

      // SIMULACIÓN DE ERROR: 20% de probabilidad
      final errorSimulado = _generarErrorAleatorio();
      if (errorSimulado != null) {
        return errorSimulado;
      }

      // ELIMINAR: Limpiar todos los items
      final cantidadItems = _carrito.length;
      _carrito.clear();

      return {
        'success': true,
        'mensaje': 'Carrito vaciado ($cantidadItems productos removidos)',
        'productosRemovidos': cantidadItems,
      };
    } catch (e) {
      // MANEJO DE ERRORES
      return {
        'success': false,
        'mensaje': 'Error al vaciar carrito: ${e.toString()}',
        'codigoError': 'ERROR_NO_CONTROLADO',
      };
    }
  }

  // ============================================================
  // FUNCIÓN 6: CALCULAR TOTALES (Subtotal, Descuento, Impuestos, Total)
  // ============================================================
  /// FUNCIÓN: Calcula el desglose completo de precios
  /// Retorna: {
  ///   subtotal: double,           // Suma de (precio × cantidad)
  ///   descuento: double,          // 10% si subtotal > $100
  ///   impuestos: double,          // 12% sobre el subtotal
  ///   total: double               // subtotal - descuento + impuestos
  /// }
  static Map<String, double> calcularTotales() {
    // CÁLCULO 1: Subtotal (precio × cantidad de cada item)
    double subtotal = _carrito.fold(
      0.0,
      (total, item) => total + item.obtenerSubtotal(),
    );

    // CÁLCULO 2: Descuento (10% si subtotal > $100)
    double descuento = 0.0;
    if (subtotal > DESCUENTO_MINIMO) {
      descuento = subtotal * DESCUENTO_PORCENTAJE;
    }

    // CÁLCULO 3: Impuestos (12% sobre el subtotal, antes del descuento)
    double impuestos = subtotal * IMPUESTO_PORCENTAJE;

    // CÁLCULO 4: Total final
    double total = subtotal - descuento + impuestos;

    return {
      'subtotal': subtotal,
      'descuento': descuento,
      'impuestos': impuestos,
      'total': total,
    };
  }

  // ============================================================
  // FUNCIÓN AUXILIAR: Obtener cantidad de items
  // ============================================================
  /// FUNCIÓN: Retorna la cantidad de productos distintos en el carrito
  static int obtenerCantidadItems() {
    return _carrito.length;
  }

  // ============================================================
  // FUNCIÓN PRIVADA: Simular delay de servidor
  // ============================================================
  /// SIMULACIÓN: Espera 1-2 segundos para simular latencia de red
  static Future<void> _simularDelayServidor() async {
    await Future.delayed(
      Duration(milliseconds: 1000 + (DateTime.now().millisecond % 1000)),
    );
  }

  // ============================================================
  // FUNCIÓN PRIVADA: Generar error aleatorio (20% probabilidad)
  // ============================================================
  /// SIMULACIÓN: Retorna uno de 4 errores posibles o null si no hay error
  /// Errores posibles:
  ///   - Stock insuficiente
  ///   - Error de conexión
  ///   - Producto no disponible
  ///   - Sesión expirada
  static Map<String, dynamic>? _generarErrorAleatorio() {
    // PROBABILIDAD: 20% = 1 de cada 5 (DateTime.now().millisecond % 5 == 0)
    if (DateTime.now().millisecond % PROBABILIDAD_ERROR == 0) {
      // SELECCIONAR: Tipo de error aleatorio (4 opciones)
      final tipoError = DateTime.now().millisecond % 4;

      switch (tipoError) {
        case 0:
          return {
            'success': false,
            'mensaje':
                'Stock insuficiente. Por favor, intenta con menor cantidad.',
            'codigoError': 'STOCK_INSUFICIENTE',
          };
        case 1:
          return {
            'success': false,
            'mensaje':
                'Error de conexión. Verifica tu internet e intenta nuevamente.',
            'codigoError': 'ERROR_CONEXION',
          };
        case 2:
          return {
            'success': false,
            'mensaje': 'Producto no disponible en este momento.',
            'codigoError': 'PRODUCTO_NO_DISPONIBLE',
          };
        case 3:
          return {
            'success': false,
            'mensaje': 'Sesión expirada. Por favor, inicia sesión nuevamente.',
            'codigoError': 'SESION_EXPIRADA',
          };
        default:
          return null;
      }
    }
    return null; // Sin error
  }
}
