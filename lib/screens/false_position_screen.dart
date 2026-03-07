import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../logic/solver.dart';

class FalsePositionScreen extends StatefulWidget {
  const FalsePositionScreen({super.key});

  @override
  State<FalsePositionScreen> createState() => _FalsePositionScreenState();
}

class _FalsePositionScreenState extends State<FalsePositionScreen> {
  final _functionController = TextEditingController(text: 'x^3 - x - 2');
  final _aController = TextEditingController(text: '1.0');
  final _bController = TextEditingController(text: '2.0');
  final _toleranceController = TextEditingController();
  final _maxIterController = TextEditingController();

  final NumericalSolver _solver = NumericalSolver();
  List<FalsePositionStep> _results = [];
  String _errorMessage = '';

  List<FlSpot> _functionSpots = [];
  List<FlSpot> _rootSpot = [];
  double _minX = 0, _maxX = 0, _minY = 0, _maxY = 0;

  @override
  void initState() {
    super.initState();
    _functionController.addListener(() {
      setState(() {
        _errorMessage = '';
        _results = [];
        _rootSpot = [];
      });
      _generateGraphSpots();
    });
    _aController.addListener(_generateGraphSpots);
    _bController.addListener(_generateGraphSpots);
    _generateGraphSpots();
  }

  @override
  void dispose() {
    _functionController.dispose();
    _aController.dispose();
    _bController.dispose();
    _toleranceController.dispose();
    _maxIterController.dispose();
    super.dispose();
  }

  void _calculate() {
    setState(() {
      _errorMessage = '';
      _results = [];
      _functionSpots = [];
      _rootSpot = [];
    });

    final function = _functionController.text;
    final aStr = _aController.text;
    final bStr = _bController.text;
    final tolStr = _toleranceController.text;
    final maxIterStr = _maxIterController.text;

    if (function.isEmpty || aStr.isEmpty || bStr.isEmpty) {
      setState(
        () => _errorMessage =
            'Por favor ingresa la función y el intervalo [a, b].',
      );
      return;
    }

    final double? a = double.tryParse(aStr);
    final double? b = double.tryParse(bStr);
    if (a == null || b == null) {
      setState(
        () => _errorMessage = 'Los límites a y b deben ser números válidos.',
      );
      return;
    }

    double tolerance = 0.001;
    if (tolStr.isNotEmpty) {
      final t = double.tryParse(tolStr);
      if (t != null && t > 0) tolerance = t;
    }

    int maxIter = 100;
    if (maxIterStr.isNotEmpty) {
      final iter = int.tryParse(maxIterStr);
      if (iter != null && iter > 0) maxIter = iter;
    }

    try {
      _results = _solver.falsePosition(
        expression: function,
        a: a,
        b: b,
        tolerance: tolerance,
        maxIterations: maxIter,
      );

      _generateGraphSpots();
      if (_results.isNotEmpty) {
        final root = _results.last.c;
        final fRoot = _solver.evaluateString(function, root);
        _rootSpot = [FlSpot(root, fRoot)];
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _generateGraphSpots() {
    final expression = _functionController.text;
    if (expression.isEmpty) return;

    double a = double.tryParse(_aController.text) ?? 1.0;
    double b = double.tryParse(_bController.text) ?? 2.0;

    _functionSpots = [];
    _rootSpot = [];

    double span = (b - a).abs();
    if (span == 0) span = 10;

    double start = a - (span * 0.5);
    double end = b + (span * 0.5);

    double step = (end - start) / 100;

    _minX = double.infinity;
    _maxX = double.negativeInfinity;
    _minY = double.infinity;
    _maxY = double.negativeInfinity;

    for (double x = start; x <= end; x += step) {
      try {
        double y = _solver.evaluateString(expression, x);
        if (y.isFinite) {
          _functionSpots.add(FlSpot(x, y));
          if (x < _minX) _minX = x;
          if (x > _maxX) _maxX = x;
          if (y < _minY) _minY = y;
          if (y > _maxY) _maxY = y;
        }
      } catch (_) {}
    }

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
        title: const Text('Regla Falsa (Falsa Posición)'),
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
                  const Text('Interpolación lineal iterativa.'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.orange.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.functions,
                          size: 16,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 8),
                        Math.tex(
                          r'c = b - \frac{f(b)(a - b)}{f(a) - f(b)}',
                          textStyle: const TextStyle(
                            fontSize: 18,
                            color: Colors.orange,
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
                      placeholder: const Text('Ejemplo: x^3 - x - 2'),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildMathChip('x²', '²', Theme.of(context)),
                          _buildMathChip('x³', '³', Theme.of(context)),
                          _buildMathChip('sin', 'sin()', Theme.of(context)),
                          _buildMathChip('cos', 'cos()', Theme.of(context)),
                          _buildMathChip('tan', 'tan()', Theme.of(context)),
                          _buildMathChip('e', 'e', Theme.of(context)),
                          _buildMathChip('ln', 'ln()', Theme.of(context)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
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
                                placeholder: const Text('Límite a'),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                      signed: true,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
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
                                placeholder: const Text('Límite b'),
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
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Tolerancia',
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 8),
                              ShadInput(
                                controller: _toleranceController,
                                placeholder: const Text('Ej. 0.001'),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Max Iter',
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 8),
                              ShadInput(
                                controller: _maxIterController,
                                placeholder: const Text('100'),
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
                        child: const Text('Calcular Raíz'),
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
                            color: Colors.orange,
                            barWidth: 2,
                            dotData: const FlDotData(show: false),
                          ),
                          if (_rootSpot.isNotEmpty)
                            LineChartBarData(
                              spots: _rootSpot,
                              isCurved: false,
                              color: Colors.redAccent,
                              barWidth: 0,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, barData, index) {
                                  return FlDotCirclePainter(
                                    radius: 6,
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
            const SizedBox(height: 32),

            Text('Tabla de Resultados', style: theme.textTheme.h3),
            const SizedBox(height: 16),
            if (_results.isNotEmpty)
              Container(
                decoration: BoxDecoration(
                  borderRadius: theme.radius,
                  border: Border.all(color: theme.colorScheme.border),
                ),
                child: ClipRRect(
                  borderRadius: theme.radius,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columnSpacing: 24,
                      headingRowColor: MaterialStateProperty.all(
                        theme.colorScheme.muted,
                      ),
                      columns: const [
                        DataColumn(label: Text('Iteración')),
                        DataColumn(label: Text('a')),
                        DataColumn(label: Text('b')),
                        DataColumn(label: Text('c (F. Pos)')),
                        DataColumn(label: Text('f(a)')),
                        DataColumn(label: Text('f(b)')),
                        DataColumn(label: Text('f(c)')),
                        DataColumn(label: Text('Error %')),
                      ],
                      rows: _results.map((step) {
                        return DataRow(
                          cells: [
                            DataCell(Text(step.iteration.toString())),
                            DataCell(Text(step.a.toStringAsFixed(6))),
                            DataCell(Text(step.b.toStringAsFixed(6))),
                            DataCell(Text(step.c.toStringAsFixed(6))),
                            DataCell(Text(step.fa.toStringAsFixed(6))),
                            DataCell(Text(step.fb.toStringAsFixed(6))),
                            DataCell(Text(step.fc.toStringAsFixed(6))),
                            DataCell(
                              Text(
                                step.iteration == 1
                                    ? '-'
                                    : '${step.error.toStringAsFixed(4)}%',
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              )
            else
              Container(
                height: 250,
                decoration: BoxDecoration(
                  color: theme.colorScheme.muted,
                  borderRadius: theme.radius,
                  border: Border.all(color: theme.colorScheme.border),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.table_chart_outlined,
                        size: 48,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Espacio reservado para la Tabla de Iteraciones',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
