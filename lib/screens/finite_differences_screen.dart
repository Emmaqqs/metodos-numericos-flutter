import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../logic/solver.dart';

class FiniteDifferencesScreen extends StatefulWidget {
  const FiniteDifferencesScreen({super.key});

  @override
  State<FiniteDifferencesScreen> createState() =>
      _FiniteDifferencesScreenState();
}

class _FiniteDifferencesScreenState extends State<FiniteDifferencesScreen> {
  final _functionController = TextEditingController(text: 'x^2');
  final _xController = TextEditingController(text: '2.0');
  final _hController = TextEditingController(text: '0.001');

  bool _useCentralDifference = true;

  final NumericalSolver _solver = NumericalSolver();
  double? _result;
  String _errorMessage = '';

  List<FlSpot> _functionSpots = [];
  List<FlSpot> _tangentSpots = [];

  double _minX = 0, _maxX = 0, _minY = 0, _maxY = 0;

  @override
  void initState() {
    super.initState();
    _functionController.addListener(() {
      setState(() {
        _errorMessage = '';
        _result = null;
        _functionSpots = [];
        _tangentSpots = [];
      });
      _generateGraphSpots();
    });
    _xController.addListener(_generateGraphSpots);
    _hController.addListener(_generateGraphSpots);
    _generateGraphSpots();
  }

  @override
  void dispose() {
    _functionController.dispose();
    _xController.dispose();
    _hController.dispose();
    super.dispose();
  }

  void _calculate() {
    setState(() {
      _errorMessage = '';
      _result = null;
      _functionSpots = [];
      _tangentSpots = [];
    });

    final function = _functionController.text;
    final xStr = _xController.text;
    final hStr = _hController.text;

    if (function.isEmpty || xStr.isEmpty || hStr.isEmpty) {
      setState(() => _errorMessage = 'Por favor ingresa todos los parámetros.');
      return;
    }

    final double? x = double.tryParse(xStr);
    final double? h = double.tryParse(hStr);

    if (x == null || h == null) {
      setState(
        () => _errorMessage =
            'Los valores numéricos requeridos deben ser válidos.',
      );
      return;
    }

    if (h == 0) {
      setState(() => _errorMessage = 'El tamaño de paso h no puede ser cero.');
      return;
    }

    try {
      if (_useCentralDifference) {
        _result = _solver.finiteDifferencesCentral(
          expression: function,
          x: x,
          h: h,
        );
      } else {
        _result = _solver.finiteDifferences(expression: function, x: x, h: h);
      }

      _generateGraphSpots();
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _generateGraphSpots() {
    final expression = _functionController.text;
    if (expression.isEmpty) return;

    final double targetX = double.tryParse(_xController.text) ?? 2.0;
    final double h = double.tryParse(_hController.text) ?? 0.001;
    double derivative = 0;

    _functionSpots = [];
    _tangentSpots = [];

    try {
      derivative = _useCentralDifference
          ? _solver.finiteDifferencesCentral(
              expression: expression,
              x: targetX,
              h: h,
            )
          : _solver.finiteDifferences(expression: expression, x: targetX, h: h);
    } catch (_) {
      return;
    }

    double span = 5.0; // Fixed span

    double start = targetX - span;
    double end = targetX + span;

    double step = (end - start) / 100;

    _minX = start;
    _maxX = end;
    _minY = double.infinity;
    _maxY = double.negativeInfinity;

    for (double currentX = start; currentX <= end; currentX += step) {
      try {
        double y = _solver.evaluateString(expression, currentX);
        if (y.isFinite) {
          _functionSpots.add(FlSpot(currentX, y));
          if (y < _minY) _minY = y;
          if (y > _maxY) _maxY = y;
        }
      } catch (_) {}
    }

    // Create tangent line
    try {
      double targetY = _solver.evaluateString(expression, targetX);
      double yStart = targetY + derivative * (start - targetX);
      double yEnd = targetY + derivative * (end - targetX);

      _tangentSpots = [
        FlSpot(start, yStart),
        FlSpot(targetX, targetY),
        FlSpot(end, yEnd),
      ];

      if (yStart < _minY) _minY = yStart;
      if (yStart > _maxY) _maxY = yStart;
      if (yEnd < _minY) _minY = yEnd;
      if (yEnd > _maxY) _maxY = yEnd;
    } catch (_) {}

    double yMargin = (_maxY - _minY).abs() * 0.1;
    if (yMargin == 0) yMargin = 1;
    _minY -= yMargin;
    _maxY += yMargin;
  }

  void _insertText(String text) {
    final selection = _functionController.selection;
    final int cursorPos = selection.isValid ? selection.baseOffset : -1;
    final String currentText = _functionController.text;

    if (cursorPos < 0) {
      _functionController.text = currentText + text;
      _functionController.selection = TextSelection.collapsed(
        offset: _functionController.text.length,
      );
      return;
    }

    final newText = currentText.replaceRange(cursorPos, cursorPos, text);
    _functionController.text = newText;

    int offsetCorrection = text.endsWith('()') ? 1 : 0;
    _functionController.selection = TextSelection.collapsed(
      offset: cursorPos + text.length - offsetCorrection,
    );
  }

  Widget _buildMathChip(String label, String insertValue, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(4),
        onTap: () => _insertText(insertValue),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: theme.colorScheme.secondaryContainer.withOpacity(0.5),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: theme.colorScheme.outline.withOpacity(0.2),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.onSecondaryContainer,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: const Text('Diferencias Finitas (Derivada)'),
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
              title: const Text('Parámetros de Derivación'),
              description: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Calcula derivadas aproximadas usando el límite.'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.lightGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: Colors.lightGreen.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.functions,
                          size: 16,
                          color: Colors.lightGreen,
                        ),
                        const SizedBox(width: 8),
                        Math.tex(
                          _useCentralDifference
                              ? r"f'(x) \approx \frac{f(x+h) - f(x-h)}{2h}"
                              : r"f'(x) \approx \frac{f(x+h) - f(x)}{h}",
                          textStyle: const TextStyle(
                            fontSize: 16,
                            color: Colors.lightGreen,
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
                  children: [
                    Row(
                      children: [
                        ShadSwitch(
                          value: _useCentralDifference,
                          onChanged: (v) =>
                              setState(() => _useCentralDifference = v),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Usar Diferencias Centradas (Mayor precisión)',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Función f(x)',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    ShadInput(
                      controller: _functionController,
                      placeholder: const Text('Función Ej. x^2'),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildMathChip('x²', '²', Theme.of(context)),
                          _buildMathChip('x³', '³', Theme.of(context)),
                          _buildMathChip('cos', 'cos()', Theme.of(context)),
                          _buildMathChip('sin', 'sin()', Theme.of(context)),
                          _buildMathChip('e', 'e', Theme.of(context)),
                          _buildMathChip('ln', 'ln()', Theme.of(context)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Punto (x)',
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 8),
                              ShadInput(
                                controller: _xController,
                                placeholder: const Text('Punto x'),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                      signed: true,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Paso (h)',
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 8),
                              ShadInput(
                                controller: _hController,
                                placeholder: const Text('Paso h (Ej. 0.001)'),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                      signed: true,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ShadButton(
                        onPressed: _calculate,
                        child: const Text('Calcular Derivada'),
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
              child: _functionSpots.isEmpty
                  ? const Center(
                      child: Text(
                        'Ingresa una función válida para visualizarla',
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
                            spots: _functionSpots,
                            isCurved: true,
                            color: Colors.grey,
                            barWidth: 2,
                            dotData: const FlDotData(show: false),
                          ),
                          if (_tangentSpots.isNotEmpty)
                            LineChartBarData(
                              spots: _tangentSpots,
                              isCurved: false,
                              color: Colors.lightGreen,
                              barWidth: 2,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, barData, index) {
                                  if (index == 1) {
                                    // the exact point
                                    return FlDotCirclePainter(
                                      radius: 6,
                                      color: Colors.lightGreen,
                                      strokeWidth: 2,
                                      strokeColor: Colors.white,
                                    );
                                  }
                                  return FlDotCirclePainter(
                                    radius: 0,
                                    color: Colors.transparent,
                                    strokeWidth: 0,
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
                  color: Colors.lightGreen.withOpacity(0.1),
                  border: Border.all(color: Colors.lightGreen.withOpacity(0.3)),
                  borderRadius: theme.radius,
                ),
                child: Column(
                  children: [
                    Text(
                      'Resultado de la Pendiente m:',
                      style: theme.textTheme.small,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _result!.toStringAsFixed(6),
                      style: theme.textTheme.h1.copyWith(
                        color: Colors.lightGreen,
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
