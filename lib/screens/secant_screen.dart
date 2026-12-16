import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../logic/solver.dart';

class SecantScreen extends StatefulWidget {
  const SecantScreen({super.key});

  @override
  State<SecantScreen> createState() => _SecantScreenState();
}

class _SecantScreenState extends State<SecantScreen> {
  final TextEditingController _functionController = TextEditingController(
    text: 'x^3 - x - 2',
  );
  final TextEditingController _x0Controller = TextEditingController(
    text: '1.0',
  );
  final TextEditingController _x1Controller = TextEditingController(
    text: '2.0',
  );
  final TextEditingController _toleranceController = TextEditingController(
    text: '0.001',
  );
  final TextEditingController _maxIterController = TextEditingController(
    text: '100',
  );

  final NumericalSolver _solver = NumericalSolver();
  List<FlSpot> _spots = [];
  List<SecantStep> _steps = [];
  double? _root;
  double _minX = -10;
  double _maxX = 10;
  double _minY = -10;
  double _maxY = 10;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _functionController.addListener(() {
      setState(() {
        _root = null;
        _steps = [];
      });
      _generateGraph();
    });
    _x0Controller.addListener(_generateGraph);
    _x1Controller.addListener(_generateGraph);
    _generateGraph();
  }

  @override
  void dispose() {
    _functionController.dispose();
    _x0Controller.dispose();
    _x1Controller.dispose();
    _toleranceController.dispose();
    _maxIterController.dispose();
    super.dispose();
  }

  void _generateGraph() {
    final expression = _functionController.text;
    if (expression.isEmpty) return;

    double x0 = double.tryParse(_x0Controller.text) ?? -10;
    double x1 = double.tryParse(_x1Controller.text) ?? 10;

    if ((x1 - x0).abs() < 1e-5) {
      x0 -= 5;
      x1 += 5;
    }

    double startX = x0 < x1 ? x0 : x1;
    double endX = x0 > x1 ? x0 : x1;

    final padding = (endX - startX).abs() * 0.5;
    startX -= (padding == 0 ? 5 : padding);
    endX += (padding == 0 ? 5 : padding);

    _minX = startX;
    _maxX = endX;

    List<FlSpot> spots = [];
    double minY = double.infinity;
    double maxY = double.negativeInfinity;

    final step = (endX - startX) / 100;

    try {
      for (double x = startX; x <= endX; x += step) {
        final y = _solver.evaluateString(expression, x);
        if (y.isFinite && !y.isNaN) {
          spots.add(FlSpot(x, y));
          if (y < minY) minY = y;
          if (y > maxY) maxY = y;
        }
      }

      if (spots.isNotEmpty) {
        setState(() {
          _spots = spots;
          final yPadding = (maxY - minY).abs() * 0.2;
          _minY = minY - (yPadding == 0 ? 5 : yPadding);
          _maxY = maxY + (yPadding == 0 ? 5 : yPadding);
          if ((_maxY - _minY).abs() < 1e-5) {
            _minY -= 5;
            _maxY += 5;
          }
        });
      }
    } catch (e) {
      setState(() {
        _spots = [];
      });
    }
  }

  void _calculate() {
    final expression = _functionController.text;
    final x0Str = _x0Controller.text;
    final x1Str = _x1Controller.text;
    final tolStr = _toleranceController.text;
    final maxIterStr = _maxIterController.text;

    if (expression.isEmpty || x0Str.isEmpty || x1Str.isEmpty) {
      setState(
        () => _errorMessage = 'Por favor completa los campos principales.',
      );
      return;
    }

    final double? x0 = double.tryParse(x0Str);
    final double? x1 = double.tryParse(x1Str);

    // Default en caso de venir vacíos
    final double tolerance = double.tryParse(tolStr) ?? 0.001;
    final int maxIterations = int.tryParse(maxIterStr) ?? 100;

    if (x0 == null || x1 == null) {
      setState(
        () => _errorMessage = 'Los valores iniciales deben ser numéricos.',
      );
      return;
    }

    try {
      final steps = _solver.secant(
        expression: expression,
        x0: x0,
        x1: x1,
        tolerance: tolerance,
        maxIterations: maxIterations,
      );

      setState(() {
        _steps = steps;
        if (steps.isNotEmpty) {
          _root = steps.last.xiPlus1;
        }
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _root = null;
        _steps = [];
      });
    }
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
        title: const Text(
          'Método de la Secante',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: theme.colorScheme.background,
        elevation: 0,
        centerTitle: false,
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
                    'Define la función f(x) y los valores iniciales x0, x1.',
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.indigoAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: Colors.indigoAccent.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.functions,
                          size: 16,
                          color: Colors.indigoAccent,
                        ),
                        const SizedBox(width: 8),
                        Math.tex(
                          r'x_{n+1} = x_n - \frac{f(x_n)(x_n - x_{n-1})}{f(x_n) - f(x_{n-1})}',
                          textStyle: TextStyle(
                            fontSize: 18,
                            color: Colors.indigoAccent,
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
                      'Función f(x)',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    ShadInput(
                      controller: _functionController,
                      placeholder: const Text('Ejemplo: x² - 4'),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildMathChip('x²', '²', Theme.of(context)),
                          _buildMathChip('x³', '³', Theme.of(context)),
                          _buildMathChip('x⁴', '⁴', Theme.of(context)),
                          _buildMathChip('cos', 'cos()', Theme.of(context)),
                          _buildMathChip('sin', 'sin()', Theme.of(context)),
                          _buildMathChip('tan', 'tan()', Theme.of(context)),
                          _buildMathChip('e', 'e', Theme.of(context)),
                          _buildMathChip('π', 'pi', Theme.of(context)),
                          _buildMathChip('√', 'sqrt()', Theme.of(context)),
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
                                'Valor (x0)',
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 8),
                              ShadInput(
                                controller: _x0Controller,
                                placeholder: const Text('x0'),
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
                                'Valor (x1)',
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 8),
                              ShadInput(
                                controller: _x1Controller,
                                placeholder: const Text('x1'),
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
                    ShadButton(
                      onPressed: _calculate,
                      child: const Text('Calcular'),
                    ),
                    if (_errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            color: theme.colorScheme.destructive,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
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
              child: _spots.isEmpty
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
                        clipData: const FlClipData.all(),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: true,
                          getDrawingHorizontalLine: (value) {
                            return FlLine(
                              color: value == 0
                                  ? Colors.white54
                                  : Colors.white10,
                              strokeWidth: value == 0 ? 1.5 : 1,
                            );
                          },
                          getDrawingVerticalLine: (value) {
                            return FlLine(
                              color: value == 0
                                  ? Colors.white54
                                  : Colors.white10,
                              strokeWidth: value == 0 ? 1.5 : 1,
                            );
                          },
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              getTitlesWidget: (value, meta) {
                                return SideTitleWidget(
                                  meta: meta,
                                  child: Text(
                                    value.toStringAsFixed(1),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                              getTitlesWidget: (value, meta) {
                                return SideTitleWidget(
                                  meta: meta,
                                  child: Text(
                                    value.toStringAsFixed(1),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(
                          show: true,
                          border: Border.all(color: Colors.white24, width: 1),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: _spots,
                            isCurved: true,
                            color: Colors.indigoAccent,
                            barWidth: 2,
                            isStrokeCapRound: true,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: Colors.indigoAccent.withOpacity(0.1),
                            ),
                          ),
                          if (_root != null &&
                              _functionController.text.isNotEmpty)
                            LineChartBarData(
                              spots: [
                                FlSpot(
                                  _root!,
                                  _solver.evaluateString(
                                    _functionController.text,
                                    _root!,
                                  ),
                                ),
                              ],
                              isCurved: false,
                              color: Colors.amber,
                              barWidth: 0,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter:
                                    (spot, percent, barData, index) =>
                                        FlDotCirclePainter(
                                          radius: 5,
                                          color: Colors.amber,
                                          strokeWidth: 2,
                                          strokeColor: Colors.white,
                                        ),
                              ),
                            ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 24),
            if (_steps.isNotEmpty)
              Container(
                decoration: BoxDecoration(
                  borderRadius: theme.radius,
                  border: Border.all(color: theme.colorScheme.border),
                ),
                child: ClipRRect(
                  borderRadius: theme.radius,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: MediaQuery.of(context).size.width - 48,
                      ),
                      child: DataTable(
                        headingRowColor: MaterialStateProperty.all(
                          theme.colorScheme.muted,
                        ),
                        headingTextStyle: TextStyle(
                          color: theme.colorScheme.foreground,
                          fontWeight: FontWeight.bold,
                        ),
                        dataTextStyle: TextStyle(
                          color: theme.colorScheme.foreground,
                        ),
                        columns: const [
                          DataColumn(label: Text('i')),
                          DataColumn(label: Text('xi-1')),
                          DataColumn(label: Text('xi')),
                          DataColumn(label: Text('f(xi)')),
                          DataColumn(label: Text('xi+1 (Raíz)')),
                          DataColumn(label: Text('Error %')),
                        ],
                        rows: _steps.map((step) {
                          return DataRow(
                            cells: [
                              DataCell(Text(step.iteration.toString())),
                              DataCell(Text(step.xiMinus1.toStringAsFixed(5))),
                              DataCell(Text(step.xi.toStringAsFixed(5))),
                              DataCell(Text(step.fxi.toStringAsFixed(5))),
                              DataCell(
                                Text(
                                  step.xiPlus1.toStringAsFixed(5),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.amber,
                                  ),
                                ),
                              ),
                              DataCell(Text(step.error.toStringAsFixed(5))),
                            ],
                          );
                        }).toList(),
                      ),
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
