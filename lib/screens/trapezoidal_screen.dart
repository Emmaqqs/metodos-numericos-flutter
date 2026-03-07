import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../logic/solver.dart';

class TrapezoidalScreen extends StatefulWidget {
  const TrapezoidalScreen({super.key});

  @override
  State<TrapezoidalScreen> createState() => _TrapezoidalScreenState();
}

class _TrapezoidalScreenState extends State<TrapezoidalScreen> {
  final _functionController = TextEditingController(text: 'x^2');
  final _aController = TextEditingController(text: '0.0');
  final _bController = TextEditingController(text: '2.0');
  final _nController = TextEditingController(text: '10');

  final NumericalSolver _solver = NumericalSolver();
  double? _result;
  String _errorMessage = '';

  List<FlSpot> _functionSpots = [];
  List<FlSpot> _fillSpots = [];
  double _minX = 0, _maxX = 0, _minY = 0, _maxY = 0;

  @override
  void initState() {
    super.initState();
    _functionController.addListener(() {
      setState(() {
        _result = null;
      });
      _generateGraphSpots();
    });
    _aController.addListener(_generateGraphSpots);
    _bController.addListener(_generateGraphSpots);
    _nController.addListener(_generateGraphSpots);
    _generateGraphSpots();
  }

  @override
  void dispose() {
    _functionController.dispose();
    _aController.dispose();
    _bController.dispose();
    _nController.dispose();
    super.dispose();
  }

  void _calculate() {
    setState(() {
      _errorMessage = '';
      _result = null;
      _functionSpots = [];
      _fillSpots = [];
    });

    final function = _functionController.text;
    final aStr = _aController.text;
    final bStr = _bController.text;
    final nStr = _nController.text;

    if (function.isEmpty || aStr.isEmpty || bStr.isEmpty || nStr.isEmpty) {
      setState(() => _errorMessage = 'Por favor ingresa todos los parámetros.');
      return;
    }

    final double? a = double.tryParse(aStr);
    final double? b = double.tryParse(bStr);
    final int? n = int.tryParse(nStr);

    if (a == null || b == null || n == null) {
      setState(
        () => _errorMessage = 'Los valores deben ser numéricos válidos.',
      );
      return;
    }

    try {
      _result = _solver.trapezoidalRule(expression: function, a: a, b: b, n: n);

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

    double a = double.tryParse(_aController.text) ?? 0.0;
    double b = double.tryParse(_bController.text) ?? 2.0;

    _functionSpots = [];
    _fillSpots = [];

    double span = (b - a).abs();
    if (span == 0) span = 10;

    // We want to graph a bit past the limits
    double start = a - (span * 0.2);
    double end = b + (span * 0.2);

    double step = (end - start) / 100;

    _minX = start;
    _maxX = end;
    _minY = double.infinity;
    _maxY = double.negativeInfinity;

    for (double x = start; x <= end; x += step) {
      try {
        double y = _solver.evaluateString(expression, x);
        if (y.isFinite) {
          _functionSpots.add(FlSpot(x, y));

          if (x >= a && x <= b) {
            _fillSpots.add(FlSpot(x, y));
          }

          if (y < _minY) _minY = y;
          if (y > _maxY) _maxY = y;
        }
      } catch (_) {}
    }

    // Limits exact points
    try {
      if (_fillSpots.isNotEmpty) {
        if (_fillSpots.first.x > a)
          _fillSpots.insert(
            0,
            FlSpot(a, _solver.evaluateString(expression, a)),
          );
        if (_fillSpots.last.x < b)
          _fillSpots.add(FlSpot(b, _solver.evaluateString(expression, b)));
      }
    } catch (_) {}

    double yMargin = (_maxY - _minY).abs() * 0.1;
    if (yMargin == 0) yMargin = 1;
    _minY -= yMargin;
    if (_minY > 0) _minY = 0; // usually you want integrals to show from 0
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
        title: const Text('Regla del Trapecio'),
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
              title: const Text('Parámetros de Integración'),
              description: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Calcula integrales aproximadas dividiendo en trapecios.',
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: Colors.deepPurple.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.functions,
                          size: 16,
                          color: Colors.deepPurple,
                        ),
                        const SizedBox(width: 8),
                        Math.tex(
                          r'\int_a^b f(x) dx \approx \frac{h}{2} [f(a) + 2\sum f(x_i) + f(b)]',
                          textStyle: const TextStyle(
                            fontSize: 16,
                            color: Colors.deepPurple,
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
                                'Límite (a)',
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 8),
                              ShadInput(
                                controller: _aController,
                                placeholder: const Text('Lím. Inf a'),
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
                                'Límite (b)',
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 8),
                              ShadInput(
                                controller: _bController,
                                placeholder: const Text('Lím. Sup b'),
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
                                'Divisiones (n)',
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 8),
                              ShadInput(
                                controller: _nController,
                                placeholder: const Text('(Ej. 10)'),
                                keyboardType: TextInputType.number,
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
                        child: const Text('Calcular Integral'),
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
                            color: Colors.deepPurple,
                            barWidth: 2,
                            dotData: const FlDotData(show: false),
                          ),
                          if (_fillSpots.isNotEmpty)
                            LineChartBarData(
                              spots: _fillSpots,
                              isCurved: true,
                              color: Colors.transparent,
                              barWidth: 0,
                              dotData: const FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                color: Colors.deepPurple.withOpacity(0.3),
                                cutOffY: 0,
                                applyCutOffY: true,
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
                  color: Colors.deepPurple.withOpacity(0.1),
                  border: Border.all(color: Colors.deepPurple.withOpacity(0.3)),
                  borderRadius: theme.radius,
                ),
                child: Column(
                  children: [
                    Text('Resultado Aproximado:', style: theme.textTheme.small),
                    const SizedBox(height: 8),
                    Text(
                      _result!.toStringAsFixed(6),
                      style: theme.textTheme.h1.copyWith(
                        color: Colors.deepPurple,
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
