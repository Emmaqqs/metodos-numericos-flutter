import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class KochSnowflakePage extends StatefulWidget {
  const KochSnowflakePage({super.key});

  @override
  State<KochSnowflakePage> createState() => _KochSnowflakePageState();
}

class _KochSnowflakePageState extends State<KochSnowflakePage> {
  int _depth = 0;

  void _incrementDepth() {
    if (_depth < 8) {
      setState(() {
        _depth++;
      });
    }
  }

  void _decrementDepth() {
    if (_depth > 0) {
      setState(() {
        _depth--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: const Text('Copo de Nieve de Koch'),
        backgroundColor: theme.colorScheme.background,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return InteractiveViewer(
                  boundaryMargin: const EdgeInsets.all(double.infinity),
                  minScale: 0.1,
                  maxScale: 10.0,
                  child: CustomPaint(
                    size: constraints.biggest,
                    painter: KochSnowflakePainter(depth: _depth),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ShadButton.secondary(
  onPressed: _decrementDepth,
  child: const Text('-'),
),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Nivel: $_depth',
                    style: theme.textTheme.h4.copyWith(color: Colors.white),
                  ),
                ),
                  ShadButton.secondary(
                    onPressed: _incrementDepth,
                    child: const Text('+'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class KochSnowflakePainter extends CustomPainter {
  final int depth;

  KochSnowflakePainter({required this.depth});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final double side = size.width * 0.8;
    final double height = side * sqrt(3) / 2;
    final Offset p1 = Offset(size.width * 0.1, size.height / 2 + height / 3);
    final Offset p2 = Offset(size.width * 0.9, size.height / 2 + height / 3);
    final Offset p3 = Offset(size.width / 2, size.height / 2 - 2 * height / 3);

    final path = Path();
    path.moveTo(p1.dx, p1.dy);
    _drawKochCurve(path, p1, p2, depth);
    _drawKochCurve(path, p2, p3, depth);
    _drawKochCurve(path, p3, p1, depth);
    path.close();

    canvas.drawPath(path, paint);
  }

  void _drawKochCurve(Path path, Offset p1, Offset p2, int depth) {
    final double dx = p2.dx - p1.dx;
    final double dy = p2.dy - p1.dy;
    final double distanceSq = dx * dx + dy * dy;

    // Culling and base case
    if (depth == 0 || distanceSq < 1.0) {
      path.lineTo(p2.dx, p2.dy);
      return;
    }

    final Offset pA = Offset(p1.dx + dx / 3, p1.dy + dy / 3);
    final Offset pB = Offset(p1.dx + 2 * dx / 3, p1.dy + 2 * dy / 3);

    const double angle = -60 * pi / 180; // Outward peak
    final Offset pC = Offset(
      pA.dx + (pB.dx - pA.dx) * cos(angle) - (pB.dy - pA.dy) * sin(angle),
      pA.dy + (pB.dx - pA.dx) * sin(angle) + (pB.dy - pA.dy) * cos(angle),
    );

    _drawKochCurve(path, p1, pA, depth - 1);
    _drawKochCurve(path, pA, pC, depth - 1);
    _drawKochCurve(path, pC, pB, depth - 1);
    _drawKochCurve(path, pB, p2, depth - 1);
  }

  @override
  bool shouldRepaint(covariant KochSnowflakePainter oldDelegate) {
    return oldDelegate.depth != depth;
  }
}
