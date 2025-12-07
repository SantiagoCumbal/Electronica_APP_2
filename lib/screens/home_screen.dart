import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../widgets/producto_card.dart';
import '../widgets/barra_navegacion.dart';
import 'carrito_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indiceNavegacion = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: _indiceNavegacion == 3 ? null : _buildAppBar(context),

      // CUERPO: Muestra la pantalla según el índice seleccionado
      body: IndexedStack(
        index: _indiceNavegacion,
        children: [
          _buildContenidoPrincipal(), // 0: Inicio
          _buildPantallaPlaceholder('Buscar', Icons.search), // 1: Buscar
          _buildPantallaPlaceholder(
            'Favoritos',
            Icons.favorite,
          ), // 2: Favoritos
          const CarritoScreen(), // 3: Carrito
          _buildPantallaPlaceholder('Perfil', Icons.person), // 4: Perfil
        ],
      ),

      bottomNavigationBar: BarraNavegacion(
        indiceActual: _indiceNavegacion,
        onTap: (indice) {
          setState(() {
            _indiceNavegacion = indice;
          });
        },
      ),
    );
  }

  // WIDGET: Pantalla placeholder para secciones no implementadas
  Widget _buildPantallaPlaceholder(String titulo, IconData icono) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icono, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            titulo,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sección en desarrollo',
            style: TextStyle(fontSize: 16, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------
  // APPBAR
  // -------------------------------------------------------
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: Row(
        children: [
          const Icon(Icons.store, color: Colors.blue),
          const SizedBox(width: 8),
          const Text(
            'Mi Tienda',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${screenWidth.toInt()}px',
              style: TextStyle(color: Colors.blue[700], fontSize: 12),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Colors.black),
          onPressed: () {},
        ),
      ],
    );
  }

  // -------------------------------------------------------
  //  CONTENIDO PRINCIPAL CON SIDEBAR
  // -------------------------------------------------------
  Widget _buildContenidoPrincipal() {
    return LayoutBuilder(
      builder: (context, constraints) {
        print("ANCHO DETECTADO: ${constraints.maxWidth}");
        if (constraints.maxWidth >= 900) {
          // DESKTOP → mostrar sidebar
          return Row(
            children: [
              SizedBox(width: 250, child: _buildSidebar()),
              Expanded(child: _buildContenidoScroll()),
            ],
          );
        }

        // MÓVIL → layout actual
        return _buildContenidoScroll();
      },
    );
  }

  // -------------------------------------------------------
  // SIDEBAR VERTICAL PARA ≥900px
  // -------------------------------------------------------
  Widget _buildSidebar() {
    final categorias = ['Todos', 'Electrónica', 'Fotografía', 'Accesorios'];

    return Container(
      color: Colors.white,
      child: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              "Categorías",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          for (final categoria in categorias)
            ListTile(
              leading: const Icon(Icons.label_outline),
              title: Text(categoria),
              onTap: () {},
            ),
        ],
      ),
    );
  }

  // -------------------------------------------------------
  // CONTENIDO SCROLLEABLE
  // -------------------------------------------------------
  Widget _buildContenidoScroll() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildEncabezado(),
          const SizedBox(height: 20),

          // Categorías móviles (se ocultan en desktop)
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 900) {
                return Column(
                  children: [_buildCategorias(), const SizedBox(height: 20)],
                );
              }
              return const SizedBox.shrink();
            },
          ),

          const Text(
            'Productos Destacados',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildGridProductos(),
        ],
      ),
    );
  }

  // -------------------------------------------------------
  // ENCABEZADO
  // -------------------------------------------------------
  Widget _buildEncabezado() {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 600) {
          return Row(
            children: [
              Expanded(child: _buildBannerPrincipal()),
              const SizedBox(width: 16),
              Expanded(child: _buildBannerSecundario()),
            ],
          );
        }
        return _buildBannerPrincipal();
      },
    );
  }

  // -------------------------------------------------------
  // BANNERS
  // -------------------------------------------------------
  Widget _buildBannerPrincipal() {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[700]!, Colors.blue[400]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  '¡Ofertas de Temporada!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Hasta 50% de descuento',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('Ver ofertas'),
                ),
              ],
            ),
          ),
          Positioned(
            right: 20,
            bottom: 20,
            child: Icon(
              Icons.local_offer,
              size: 80,
              color: Colors.white.withOpacity(0.3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerSecundario() {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: Colors.orange[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_shipping, size: 40, color: Colors.orange[700]),
            const SizedBox(height: 8),
            Text(
              'Envío Gratis',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.orange[900],
              ),
            ),
            Text(
              'En compras +\$50',
              style: TextStyle(color: Colors.orange[700]),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------
  // CATEGORÍAS MÓVILES (HORIZONTALES)
  // -------------------------------------------------------
  Widget _buildCategorias() {
    final categorias = ['Todos', 'Electrónica', 'Fotografía', 'Accesorios'];

    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categorias.length,
        itemBuilder: (context, index) {
          final seleccionado = index == 0;

          return Container(
            margin: const EdgeInsets.only(right: 12),
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: seleccionado ? Colors.blue : Colors.white,
                foregroundColor: seleccionado ? Colors.white : Colors.black,
                elevation: seleccionado ? 2 : 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: seleccionado ? Colors.blue : Colors.grey[300]!,
                  ),
                ),
              ),
              child: Text(categorias[index]),
            ),
          );
        },
      ),
    );
  }

  // -------------------------------------------------------
  // GRID RESPONSIVO DE PRODUCTOS
  // -------------------------------------------------------
  Widget _buildGridProductos() {
    return LayoutBuilder(
      builder: (context, constraints) {
        int columnas;
        double ratio;

        if (constraints.maxWidth >= 1200) {
          columnas = 4;
          ratio = 0.75;
        } else if (constraints.maxWidth >= 900) {
          columnas = 3;
          ratio = 0.75;
        } else if (constraints.maxWidth >= 600) {
          columnas = 3;
          ratio = 0.7;
        } else {
          columnas = 2;
          ratio = 0.65;
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columnas,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: ratio,
          ),
          itemCount: productosEjemplo.length,
          itemBuilder: (context, index) {
            return ProductoCard(
              producto: productosEjemplo[index],
              onReturn: () {
                // ACTUALIZACIÓN: Forzar reconstrucción para actualizar badge del carrito
                setState(() {});
              },
            );
          },
        );
      },
    );
  }
}
