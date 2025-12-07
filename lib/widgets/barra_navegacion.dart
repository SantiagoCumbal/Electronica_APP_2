import 'package:flutter/material.dart';
import '../services/carrito_service.dart';

class BarraNavegacion extends StatelessWidget {
  final int indiceActual;
  final Function(int) onTap;

  const BarraNavegacion({
    super.key,
    required this.indiceActual,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      // ROW: Organiza los botones horizontalmente
      child: Row(
        children: [
          // EXPANDED: Cada botón ocupa el mismo espacio
          _buildBotonNav(0, Icons.home, 'Inicio'),
          _buildBotonNav(1, Icons.search, 'Buscar'),
          _buildBotonNav(2, Icons.favorite, 'Favoritos'),
          _buildBotonNavCarrito(3, Icons.shopping_cart, 'Carrito'),
          _buildBotonNav(4, Icons.person, 'Perfil'),
        ],
      ),
    );
  }

  Widget _buildBotonNav(int indice, IconData icono, String label) {
    final bool estaActivo = indice == indiceActual;

    // EXPANDED: Distribuye el espacio equitativamente entre todos los botones
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(indice),
        child: Container(
          color: Colors.transparent,
          // COLUMN: Icono arriba, texto abajo
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icono,
                color: estaActivo ? Colors.blue : Colors.grey,
                size: 26,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: estaActivo ? Colors.blue : Colors.grey,
                  fontSize: 11,
                  fontWeight: estaActivo ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // WIDGET: Botón especial para carrito con badge de cantidad
  Widget _buildBotonNavCarrito(int indice, IconData icono, String label) {
    final bool estaActivo = indice == indiceActual;
    final cantidadItems = CarritoService.obtenerCarrito().length;

    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(indice),
        child: Container(
          color: Colors.transparent,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // STACK: Para mostrar el badge sobre el icono
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    icono,
                    color: estaActivo ? Colors.blue : Colors.grey,
                    size: 26,
                  ),
                  // BADGE: Muestra cantidad de items si hay alguno
                  if (cantidadItems > 0)
                    Positioned(
                      right: -8,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Text(
                          cantidadItems > 9 ? '9+' : '$cantidadItems',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: estaActivo ? Colors.blue : Colors.grey,
                  fontSize: 11,
                  fontWeight: estaActivo ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
