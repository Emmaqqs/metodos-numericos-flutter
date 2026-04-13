import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../logic/solver.dart';

class BisectionScreen extends StatefulWidget {
  const BisectionScreen({super.key});

  @override
  State<BisectionScreen> createState() => _BisectionScreenState();
}

class _BisectionScreenState extends State<BisectionScreen> {
  final TextEditingController _functionController = TextEditingController(
    text: 'x^3 - x - 2',
  );
  final TextEditingController _aController = TextEditingController(text: '1.0');
  final TextEditingController _bController = TextEditingController(text: '2.0');
  final TextEditingController _toleranceController = TextEditingController(
    text: '0.001',
  );
  final TextEditingController _maxIterController = TextEditingController(
    text: '100',
  );

  final NumericalSolver _solver = NumericalSolver();
  List<FlSpot> _spots = [];
  List<BisectionStep> _steps = [];
  List<Map<String, dynamic>> _tabulation = [];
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
      _generateTabulation();
    });
    _aController.addListener(_generateGraph);
    _bController.addListener(_generateGraph);
    _generateGraph();
    _generateTabulation();
  }

  void _generateTabulation() {
    final expression = _functionController.text;
    if (expression.isEmpty) return;
    try {
      final tab = _solver.generateTabulation(expression, -5, 5);
      if (mounted) {
        setState(() {
          _tabulation = tab;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _tabulation = [];
        });
      }
    }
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

  void _generateGraph() {
    final expression = _functionController.text;
    if (expression.isEmpty) return;

    double a = double.tryParse(_aController.text) ?? -10;
    double b = double.tryParse(_bController.text) ?? 10;

    // Asegurarnos que haya un rango visible incluso si hay error en entradas
    if ((b - a).abs() < 1e-5) {
      a -= 5;
      b += 5;
    }

    // Definimos el rango a mostrar
    double startX = a < b ? a : b;
    double endX = a > b ? a : b;

    final padding = (endX - startX).abs() * 0.5;
    startX -= (padding == 0 ? 5 : padding);
    endX += (padding == 0 ? 5 : padding);

    _minX = startX;
    _maxX = endX;

    List<FlSpot> spots = [];
    double minY = double.infinity;
    double maxY = double.negativeInfinity;

    final step = (endX - startX) / 100; // 100 puntos de resolución

    try {
      for (double x = startX; x <= endX; x += step) {
        double y = _solver.evaluateString(expression, x);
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
          // Si _minY y _maxY son iguales (ej: f(x) = constante), agregamos padding artificial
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
    final aStr = _aController.text;
    final bStr = _bController.text;
    final tolStr = _toleranceController.text;
    final maxIterStr = _maxIterController.text;

    if (expression.isEmpty || aStr.isEmpty || bStr.isEmpty) {
      setState(
        () => _errorMessage = 'Por favor completa los campos principales.',
      );
      return;
    }

    final double? a = double.tryParse(aStr);
    final double? b = double.tryParse(bStr);

    // Tomar defaults si el usuario dejó estos campos opcionales en blanco o con caracteres inválidos
    final double tolerance = double.tryParse(tolStr) ?? 0.001;
    final int maxIterations = int.tryParse(maxIterStr) ?? 100;

    if (a == null || b == null) {
      setState(() => _errorMessage = 'Intervalos a y b deben ser numéricos.');
      return;
    }

    try {
      final steps = _solver.bisection(
        expression: expression,
        a: a,
        b: b,
        tolerance: tolerance,
        maxIterations: maxIterations,
      );

      setState(() {
        _steps = steps;
        if (steps.isNotEmpty) {
          _root = steps.last.c;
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

    // Insertar justo donde está el cursor
    final newText = currentText.replaceRange(cursorPos, cursorPos, text);
    _functionController.text = newText;

    // Si es una función como cos(), poner el cursor dentro del paréntesis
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
    // Obtenemos el esquema de colores para los placeholders
    final theme = ShadTheme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: const Text(
          'Método de Bisección',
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
            // Tarjeta de entrada de parámetros
            ShadCard(
              title: const Text('Parámetros de Entrada'),
              description: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Define la función f(x) y el intervalo de búsqueda [a, b].',
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.cyan.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.cyan.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.functions, size: 16, color: Colors.cyan),
                        const SizedBox(width: 8),
                        Math.tex(
                          r'x_m = \frac{a + b}{2}',
                          textStyle: TextStyle(
                            fontSize: 18,
                            color: Colors.cyan,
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
                    // Input Función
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
                    // Ribbon de ayuda matemática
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

                    // Inputs Intervalos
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
                                placeholder: const Text('a'),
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
                                placeholder: const Text('b'),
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

                    // Botón Calcular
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

            // Fase 1: Tabulación
            if (_tabulation.isNotEmpty)
              ShadCard(
                title: const Text('Fase 1: Búsqueda del Intervalo (Tabulación)'),
                description: const Text('Evaluando de x = -5 a x = 5 para encontrar un cambio de signo (Raíz)'),
                child: Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      spacing: 12.0,
                      runSpacing: 12.0,
                      alignment: WrapAlignment.center,
                      children: _tabulation.asMap().entries.map((entry) {
                        int idx = entry.key;
                        Map<String, dynamic> row = entry.value;
                        final x = row['x'] as double;
                        final fx = row['fx'] as double;
                        
                        // Checar si hay cambio de signo con el siguiente
                        bool signChange = false;
                        if (idx < _tabulation.length - 1) {
                          final nx = _tabulation[idx + 1]['fx'] as double;
                          if (fx * nx < 0) {
                            signChange = true;
                          }
                        }

                        bool isSelected = _aController.text == x.toStringAsFixed(0) && _bController.text == (x + 1).toStringAsFixed(0);

                        return Container(
                          width: 150,
                          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? Colors.blue.withOpacity(0.15) 
                                : (signChange ? Colors.green.withOpacity(0.15) : theme.colorScheme.muted.withOpacity(0.3)),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected 
                                  ? Colors.blue 
                                  : (signChange ? Colors.green : theme.colorScheme.border),
                              width: isSelected || signChange ? 2 : 1,
                            ),
                            boxShadow: isSelected 
                                ? [BoxShadow(color: Colors.blue.withOpacity(0.2), blurRadius: 10, spreadRadius: 2)]
                                : (signChange ? [BoxShadow(color: Colors.green.withOpacity(0.1), blurRadius: 8, spreadRadius: 2)] : []),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'x = ${x.toStringAsFixed(0)}', 
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: theme.colorScheme.foreground,
                                )
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'f(x) = ${fx.toStringAsFixed(3)}', 
                                style: TextStyle(
                                  fontSize: 13,
                                  color: theme.colorScheme.mutedForeground,
                                )
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                height: 32,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                     backgroundColor: isSelected
                                         ? Colors.blue.withOpacity(0.2)
                                         : (signChange 
                                             ? Colors.green.withOpacity(0.2) 
                                             : theme.colorScheme.secondary.withOpacity(0.2)),
                                     foregroundColor: isSelected
                                         ? Colors.blue[300]
                                         : (signChange 
                                             ? Colors.greenAccent 
                                             : theme.colorScheme.foreground.withOpacity(0.8)),
                                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                     padding: const EdgeInsets.symmetric(horizontal: 12),
                                     elevation: 0,
                                  ),
                                  onPressed: () {
                                     _aController.text = x.toStringAsFixed(0);
                                     _bController.text = (x + 1).toStringAsFixed(0);
                                  },
                                  child: Text(
                                    isSelected ? 'Seleccionado' : 'Usar [x, x+1]', 
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
                                    )
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 32),

            // Área de Resultados (Tabla Numérica)
            Text('Proceso Numérico', style: theme.textTheme.h4),
            const SizedBox(height: 16),

            // Tabla o Placeholder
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
                        dataRowMaxHeight: double.infinity,
                        dataRowMinHeight: 60,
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
                          DataColumn(label: Text('a')),
                          DataColumn(label: Text('f(a)')),
                          DataColumn(label: Text('b')),
                          DataColumn(label: Text('f(b)')),
                          DataColumn(label: Text('c (Raíz)')),
                          DataColumn(label: Text('f(c)')),
                          DataColumn(label: Text('Error Abs')),
                          DataColumn(label: Text('Proc.')),
                        ],
                        rows: _steps.map((step) {
                          return DataRow(
                            cells: [
                              DataCell(Text(step.iteration.toString())),
                              DataCell(Text(step.a.toStringAsFixed(6))),
                              DataCell(Text(step.fa.toStringAsFixed(6))),
                              DataCell(Text(step.b.toStringAsFixed(6))),
                              DataCell(Text(step.fb.toStringAsFixed(6))),
                              DataCell(
                                Text(
                                  step.c.toStringAsFixed(6),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.amber,
                                  ),
                                ),
                              ),
                              DataCell(Text(step.fc.toStringAsFixed(6))),
                              DataCell(Text(step.error.toStringAsFixed(6))),
                              DataCell(
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                                  child: Container(
                                    constraints: const BoxConstraints(minWidth: 150),
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: step.procedure.split('\n').map((line) {
                                          return Padding(
                                            padding: const EdgeInsets.only(bottom: 4.0, right: 32.0),
                                            child: Math.tex(
                                              line,
                                              textStyle: const TextStyle(fontSize: 13),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              )
            else
              // Placeholder para Tabla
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

            const SizedBox(height: 32),

            // Análisis visual (Gráfica)
            Text('Análisis Visual', style: theme.textTheme.h4),
            const SizedBox(height: 16),

            // Gráfica con fl_chart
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
                            color: Colors.cyan,
                            barWidth: 2,
                            isStrokeCapRound: true,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: Colors.cyan.withOpacity(0.1),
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
          ],
        ),
      ),
    );
  }
}
