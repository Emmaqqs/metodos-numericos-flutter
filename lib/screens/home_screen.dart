import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'bisection_screen.dart';
import 'newton_screen.dart';
import 'secant_screen.dart';
import 'false_position_screen.dart';
import 'lagrange_screen.dart';
import 'newton_interpolation_screen.dart';
import 'trapezoidal_screen.dart';
import 'simpson_screen.dart';
import 'finite_differences_screen.dart';
import 'fractal_tree_screen.dart';
import 'koch_snowflake_screen.dart';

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
        'icon': Icons.call_split_rounded,
        'color': Colors.cyan,
        'formula': r'x_m = \frac{a + b}{2}',
        'route': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const BisectionScreen()),
        ),
      },
      {
        'title': 'Newton-Raphson',
        'description':
            'Método abierto iterativo de rápida convergencia basado en la derivada.',
        'icon': Icons.insights_rounded,
        'color': Colors.teal,
        'formula': r'x_{n+1} = x_n - \frac{f(x_n)}{f^{\prime}(x_n)}',
        'route': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const NewtonScreen()),
        ),
      },
      {
        'title': 'Método de la Secante',
        'description':
            'Método iterativo similar a Newton-Raphson pero aproxima la derivada.',
        'icon': Icons.linear_scale_rounded,
        'color': Colors.indigoAccent,
        'formula':
            r'x_{n+1} = x_n - \frac{f(x_n)(x_n - x_{n-1})}{f(x_n) - f(x_{n-1})}',
        'route': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SecantScreen()),
        ),
      },
      {
        'title': 'Regla Falsa (Falsa Posición)',
        'description':
            'Variante de bisección usando interpolación lineal iterativamente.',
        'icon': Icons.timeline_rounded,
        'color': Colors.orange,
        'formula': r'c = b - \frac{f(b)(a - b)}{f(a) - f(b)}',
        'route': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const FalsePositionScreen()),
        ),
      },
      {
        'title': 'Interpolación Lagrange',
        'description':
            'Genera un polinomio que pasa por todos los puntos establecidos.',
        'icon': Icons.scatter_plot_rounded,
        'color': Colors.amber.shade700,
        'formula': r'P(x) = \sum y_i \prod \frac{x - x_j}{x_i - x_j}',
        'route': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const LagrangeScreen()),
        ),
      },
      {
        'title': 'Interpolación Newton',
        'description':
            'Polinomios progresivos utilizando diferencias divididas.',
        'icon': Icons.line_axis_rounded,
        'color': Colors.redAccent,
        'formula': r'P(x) = f[x_0] + f[x_0, x_1](x - x_0) + \dots',
        'route': () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const NewtonInterpolationScreen(),
          ),
        ),
      },
      {
        'title': 'Árbol Fractal',
        'description':
            'Genera un árbol fractal geométrico de forma recursiva.',
        'icon': Icons.park_rounded,
        'color': Colors.green,
        'formula': r'rama \to 2 \times rama_{\theta}',
        'route': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const FractalTreePage()),
        ),
      },
      {
        'title': 'Copo de Nieve de Koch',
        'description':
            'Fractal generado por la sustitución recursiva de segmentos de línea.',
        'icon': Icons.ac_unit_rounded,
        'color': Colors.blue,
        'formula': r'L \to L/3, L/3, L/3, L/3',
        'route': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const KochSnowflakePage()),
        ),
      },
      {
        'title': 'Regla del Trapecio',
        'description':
            'Cálculo de integral definida dividiendo todo en trapecios.',
        'icon': Icons.area_chart_rounded,
        'color': Colors.deepPurple,
        'formula': r'\int \approx \frac{h}{2} [f(a) + 2\sum f(x_i) + f(b)]',
        'route': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const TrapezoidalScreen()),
        ),
      },
      {
        'title': 'Simpson 1/3 (Integrales)',
        'description':
            'Área bajo la curva aproxima mediante parábolas. (n par).',
        'icon': Icons.stacked_line_chart_rounded,
        'color': Colors.pinkAccent,
        'formula':
            r'\int \approx \frac{h}{3} [f_0 + 4\Sigma_{i} + 2\Sigma_{p} + f_n]',
        'route': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SimpsonScreen()),
        ),
      },
      {
        'title': 'Diferencias Finitas',
        'description':
            'Derivación numérica usando aproximación hacia adelante (límite).',
        'icon': Icons.architecture_rounded,
        'color': Colors.lightGreen,
        'formula': r"f'(x) \approx \frac{f(x+h) - f(x)}{h}",
        'route': () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const FiniteDifferencesScreen(),
          ),
        ),
      },
    ];

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200.0,
            floating: false,
            pinned: true,
            backgroundColor: theme.colorScheme.background,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      theme.colorScheme.background,
                      theme.colorScheme.primary.withOpacity(0.15),
                      theme.colorScheme.background,
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    // Grid pattern background
                    Positioned.fill(
                      child: CustomPaint(
                        painter: GridPainter(
                          color: theme.colorScheme.border.withOpacity(0.5),
                        ),
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24.0,
                          vertical: 16.0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withOpacity(
                                  0.2,
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: theme.colorScheme.primary.withOpacity(
                                    0.5,
                                  ),
                                ),
                              ),
                              child: Text(
                                'Laboratorio Matemático',
                                style: TextStyle(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 10,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Numerical\nLab',
                              style: theme.textTheme.h1.copyWith(
                                fontSize: 36,
                                height: 1.1,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Explora algoritmos de análisis numérico de forma interactiva.',
                              style: theme.textTheme.large.copyWith(
                                color: theme.colorScheme.mutedForeground,
                                fontWeight: FontWeight.normal,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16.0),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final method = methods[index];
                final color = method['color'] as Color;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: InkWell(
                    onTap: method['route'] as VoidCallback,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: theme.colorScheme.border,
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -20,
                              top: -20,
                              child: Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: color.withOpacity(0.05),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: color.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: color.withOpacity(0.3),
                                          ),
                                        ),
                                        child: Icon(
                                          method['icon'] as IconData,
                                          size: 20,
                                          color: color,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          method['title'] as String,
                                          style: theme.textTheme.h4.copyWith(
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: -0.5,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_forward_ios_rounded,
                                        color: theme.colorScheme.mutedForeground
                                            .withOpacity(0.5),
                                        size: 14,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    method['description'] as String,
                                    style: theme.textTheme.p.copyWith(
                                      color: theme.colorScheme.mutedForeground,
                                      height: 1.3,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                      horizontal: 16,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.background
                                          .withOpacity(0.5),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Math.tex(
                                      method['formula'] as String,
                                      textStyle: TextStyle(
                                        fontSize: 13,
                                        color: color.withOpacity(0.9),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }, childCount: methods.length),
            ),
          ),
        ],
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  final Color color;

  GridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0;

    const spacing = 30.0;

    for (double i = 0; i < size.width; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }

    for (double i = 0; i < size.height; i += spacing) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
