import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../logic/solver.dart';

class NewtonInterpolationScreen extends StatefulWidget {
  const NewtonInterpolationScreen({super.key});

  @override
  State<NewtonInterpolationScreen> createState() =>
      _NewtonInterpolationScreenState();
}

class _NewtonInterpolationScreenState extends State<NewtonInterpolationScreen> {
  final _xValuesController = TextEditingController(text: '1, 2, 3');
  final _yValuesController = TextEditingController(text: '1.5, 2.5, 1.0');
  final _targetXController = TextEditingController(text: '1.5');

  final NumericalSolver _solver = NumericalSolver();
  double? _result;
  String _errorMessage = '';

  List<FlSpot> _pointSpots = [];
  List<FlSpot> _curveSpots = [];
  List<FlSpot> _targetSpot = [];

  double _minX = 0, _maxX = 0, _minY = 0, _maxY = 0;

  @override
  void initState() {
    super.initState();
    _calculate();
  }

  @override
  void dispose() {
    _xValuesController.dispose();
    _yValuesController.dispose();
    _targetXController.dispose();
    super.dispose();
  }

  void _calculate() {
    setState(() {
      _errorMessage = '';
      _result = null;
      _pointSpots = [];
      _curveSpots = [];
      _targetSpot = [];
    });

    final xStr = _xValuesController.text;
    final yStr = _yValuesController.text;
    final targetStr = _targetXController.text;

    if (xStr.isEmpty || yStr.isEmpty || targetStr.isEmpty) {
      setState(() => _errorMessage = 'Por favor ingresa todos los parámetros.');
      return;
    }

    try {
      final List<double> xList = xStr
          .split(',')
          .map((e) => double.parse(e.trim()))
          .toList();
      final List<double> yList = yStr
          .split(',')
          .map((e) => double.parse(e.trim()))
          .toList();
      final double targetX = double.parse(targetStr.trim());

      _result = _solver.newtonInterpolation(
        x: xList,
        y: yList,
        targetX: targetX,
      );

      _generateGraphSpots(xList, yList, targetX, _result!);
    } catch (e) {
      setState(() {
        _errorMessage =
            'Por favor asegúrate de poner los números separados por comas y de forma correcta. Detalles: ${e.toString().replaceFirst('Exception: ', '')}';
      });
    }
  }

  void _generateGraphSpots(
    List<double> x,
    List<double> y,
    double targetX,
    double targetY,
  ) {
    _minX = double.infinity;
    _maxX = double.negativeInfinity;
    _minY = double.infinity;
    _maxY = double.negativeInfinity;

    for (int i = 0; i < x.length; i++) {
      _pointSpots.add(FlSpot(x[i], y[i]));
      if (x[i] < _minX) _minX = x[i];
      if (x[i] > _maxX) _maxX = x[i];
      if (y[i] < _minY) _minY = y[i];
      if (y[i] > _maxY) _maxY = y[i];
    }

    _targetSpot = [FlSpot(targetX, targetY)];
    if (targetX < _minX) _minX = targetX;
    if (targetX > _maxX) _maxX = targetX;
    if (targetY < _minY) _minY = targetY;
    if (targetY > _maxY) _maxY = targetY;

    // Build the curve for Newton D.D
    double span = (_maxX - _minX).abs();
    if (span == 0) span = 10;
    double step = span / 50;

    for (double currentX = _minX; currentX <= _maxX; currentX += step) {
      try {
        double currentY = _solver.newtonInterpolation(
          x: x,
          y: y,
          targetX: currentX,
        );
        if (currentY.isFinite) {
          _curveSpots.add(FlSpot(currentX, currentY));
          if (currentY < _minY) _minY = currentY;
          if (currentY > _maxY) _maxY = currentY;
        }
      } catch (_) {}
    }

    double xMargin = (_maxX - _minX).abs() * 0.1;
    double yMargin = (_maxY - _minY).abs() * 0.1;
    if (xMargin == 0) xMargin = 1;
    if (yMargin == 0) yMargin = 1;

    _minX -= xMargin;
    _maxX += xMargin;
    _minY -= yMargin;
    _maxY += yMargin;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: const Text('Interpolación Newton'),
        backgroundColor: theme.colorScheme.background,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ShadCard(
              title: const Text('Parámetros de Entrada'),
              description: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Diferencias divididas para construir polinomios progresivos.',
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: Colors.redAccent.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.functions,
                          size: 16,
                          color: Colors.redAccent,
                        ),
                        const SizedBox(width: 8),
                        Math.tex(
                          r'P(x) = f[x_0] + f[x_0, x_1](x - x_0) + \dots',
                          textStyle: const TextStyle(
                            fontSize: 16,
                            color: Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Valores X',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    ShadInput(
                      controller: _xValuesController,
                      placeholder: const Text('Ej. 1, 2, 3'),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Valores Y',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    ShadInput(
                      controller: _yValuesController,
                      placeholder: const Text('Ej. 4.5, 6, 2'),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'X a interpolar',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    ShadInput(
                      controller: _targetXController,
                      placeholder: const Text('Ej. 1.5'),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ShadButton(
                        onPressed: _calculate,
                        child: const Text('Interpolar por Newton'),
                      ),
                    ),
                    if (_errorMessage.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage,
                        style: TextStyle(
                          color: theme.colorScheme.destructive,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),
            Text('Análisis Visual y Resultados', style: theme.textTheme.h4),
            const SizedBox(height: 16),

            Container(
              height: 300,
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: theme.colorScheme.muted.withOpacity(0.2),
                borderRadius: theme.radius,
                border: Border.all(color: theme.colorScheme.border),
              ),
              child: _pointSpots.isEmpty
                  ? const Center(
                      child: Text(
                        'Datos insuficientes para graficar',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : LineChart(
                      LineChartData(
                        minX: _minX,
                        maxX: _maxX,
                        minY: _minY,
                        maxY: _maxY,
                        lineBarsData: [
                          LineChartBarData(
                            spots: _curveSpots,
                            isCurved: true,
                            color: Colors.redAccent,
                            barWidth: 2,
                            dotData: const FlDotData(show: false),
                          ),
                          LineChartBarData(
                            spots: _pointSpots,
                            isCurved: false,
                            color:
                                Colors.transparent, // Only displaying the dots
                            barWidth: 0,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) {
                                return FlDotCirclePainter(
                                  radius: 5,
                                  color: theme.colorScheme.mutedForeground,
                                  strokeWidth: 2,
                                  strokeColor: Colors.white,
                                );
                              },
                            ),
                          ),
                          LineChartBarData(
                            spots: _targetSpot,
                            isCurved: false,
                            color: Colors.transparent,
                            barWidth: 0,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) {
                                return FlDotCirclePainter(
                                  radius: 8,
                                  color: Colors.redAccent,
                                  strokeWidth: 2,
                                  strokeColor: Colors.white,
                                );
                              },
                            ),
                          ),
                        ],
                        titlesData: const FlTitlesData(
                          topTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        gridData: const FlGridData(
                          show: true,
                          drawVerticalLine: true,
                          drawHorizontalLine: true,
                        ),
                        borderData: FlBorderData(
                          show: true,
                          border: Border.all(color: theme.colorScheme.border),
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 24),
            if (_result != null)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withOpacity(0.1),
                  border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
                  borderRadius: theme.radius,
                ),
                child: Column(
                  children: [
                    Text(
                      'Resultado Interpolado f(x):',
                      style: theme.textTheme.small,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _result!.toStringAsFixed(6),
                      style: theme.textTheme.h1.copyWith(
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                height: 100,
                decoration: BoxDecoration(
                  color: theme.colorScheme.muted,
                  borderRadius: theme.radius,
                  border: Border.all(color: theme.colorScheme.border),
                ),
                child: const Center(
                  child: Text(
                    'Espacio reservado para el Resultado',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
