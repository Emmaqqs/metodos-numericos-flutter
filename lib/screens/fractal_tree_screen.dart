import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class FractalTreePage extends StatefulWidget {
  const FractalTreePage({super.key});

  @override
  State<FractalTreePage> createState() => _FractalTreePageState();
}

class _FractalTreePageState extends State<FractalTreePage> {
  double _angle = 30;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: const Text('Fractal Tree'),
        backgroundColor: theme.colorScheme.background,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: CustomPaint(
              painter: FractalTreePainter(angle: _angle),
              child: Container(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ShadSlider(
              min: 0,
              max: 90,
              initialValue: _angle,
              onChanged: (value) {
                setState(() {
                  _angle = value;
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}

class FractalTreePainter extends CustomPainter {
  final double angle;
  final int maxDepth = 10;

  FractalTreePainter({required this.angle});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..strokeWidth = 2;
    _drawBranch(canvas, size.width / 2, size.height, -90, 120, 0, paint);
  }

  void _drawBranch(Canvas canvas, double x1, double y1, double angle,
      double length, int depth, Paint paint) {
    if (depth == maxDepth) return;

    final double x2 = x1 + length * cos(angle * pi / 180);
    final double y2 = y1 + length * sin(angle * pi / 180);

    final t = depth / (maxDepth - 1);
    paint.color = Color.lerp(Colors.green, Colors.cyan, t)!;
    paint.strokeWidth = 10 * (1 - t);

    canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);

    _drawBranch(
        canvas, x2, y2, angle - this.angle, length * 0.75, depth + 1, paint);
    _drawBranch(
        canvas, x2, y2, angle + this.angle, length * 0.75, depth + 1, paint);
  }

  @override
  bool shouldRepaint(covariant FractalTreePainter oldDelegate) {
    return oldDelegate.angle != angle;
  }
}