import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'bisection_screen.dart';
import 'newton_screen.dart';
import 'secant_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    // Lista de métodos disponibles
    final methods = [
      {
        'title': 'Método de Bisección',
        'description':
            'Encuentra raíces de funciones continuas dividiendo el intervalo a la mitad.',
        'icon': Icons.call_split,
        'route': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const BisectionScreen()),
        ),
      },
      {
        'title': 'Newton-Raphson',
        'description':
            'Método abierto iterativo basado en la derivada de la función.',
        'icon': Icons.insights,
        'route': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const NewtonScreen()),
        ),
      },
      {
        'title': 'Secante',
        'description':
            'Método iterativo similar a Newton-Raphson pero sin derivadas.',
        'icon': Icons.linear_scale,
        'route': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SecantScreen()),
        ),
      },
    ];

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: const Text(
          'Numerical Lab',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.colorScheme.background,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Cabecera / Bienvenida
            Container(
              padding: const EdgeInsets.symmetric(
                vertical: 32.0,
                horizontal: 24.0,
              ),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                borderRadius: theme.radius,
                border: Border.all(
                  color: theme.colorScheme.primary.withOpacity(0.2),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.calculate_outlined,
                    size: 64,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text('Bienvenido', style: theme.textTheme.h2),
                  const SizedBox(height: 8),
                  Text(
                    'Laboratorio interactivo de Métodos Numéricos',
                    style: theme.textTheme.large.copyWith(
                      color: theme.colorScheme.mutedForeground,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Sección de Métodos
            Text('Métodos Disponibles', style: theme.textTheme.h4),
            const SizedBox(height: 16),

            // Grid de tarjetas de métodos
            LayoutBuilder(
              builder: (context, constraints) {
                // Determine the number of columns based on screen width
                int crossAxisCount = constraints.maxWidth > 800
                    ? 3
                    : (constraints.maxWidth > 500 ? 2 : 1);

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 16.0,
                    mainAxisSpacing: 16.0,
                    childAspectRatio: 1.5,
                  ),
                  itemCount: methods.length,
                  itemBuilder: (context, index) {
                    final method = methods[index];
                    return GestureDetector(
                      onTap: method['route'] as VoidCallback,
                      child: Container(
                        padding: const EdgeInsets.all(20.0),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.card,
                          borderRadius: theme.radius,
                          border: Border.all(color: theme.colorScheme.border),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              method['icon'] as IconData,
                              size: 32,
                              color: theme.colorScheme.primary,
                            ),
                            const Spacer(),
                            Text(
                              method['title'] as String,
                              style: theme.textTheme.large.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              method['description'] as String,
                              style: TextStyle(
                                color: theme.colorScheme.mutedForeground,
                                fontSize: 13,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
