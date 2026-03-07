import 'package:math_expressions/math_expressions.dart';

/// Representa una iteración del método de la bisección.
class BisectionStep {
  final int iteration;
  final double a;
  final double b;
  final double c;
  final double error;

  const BisectionStep({
    required this.iteration,
    required this.a,
    required this.b,
    required this.c,
    required this.error,
  });
}

/// Representa una iteración del método de Falsa Posición (Regla Falsa).
class FalsePositionStep {
  final int iteration;
  final double a;
  final double b;
  final double c;
  final double fa;
  final double fb;
  final double fc;
  final double error;

  const FalsePositionStep({
    required this.iteration,
    required this.a,
    required this.b,
    required this.c,
    required this.fa,
    required this.fb,
    required this.fc,
    required this.error,
  });
}

/// Representa una iteración del método de Newton-Raphson.
class NewtonStep {
  final int iteration;
  final double xi;
  final double fxi;
  final double fpxi;
  final double xiPlus1;
  final double error;

  const NewtonStep({
    required this.iteration,
    required this.xi,
    required this.fxi,
    required this.fpxi,
    required this.xiPlus1,
    required this.error,
  });
}

/// Representa una iteración del método de la Secante.
class SecantStep {
  final int iteration;
  final double xiMinus1;
  final double xi;
  final double fxi;
  final double xiPlus1;
  final double error;

  const SecantStep({
    required this.iteration,
    required this.xiMinus1,
    required this.xi,
    required this.fxi,
    required this.xiPlus1,
    required this.error,
  });
}

/// Lógica principal para la resolución de métodos numéricos.
class NumericalSolver {
  /// Limpia y formatea la expresión para que el parser la entienda correctamente
  /// (Ej. convierte '4x' en '4*x', '3(x)' en '3*(x)')
  String sanitizeExpression(String expr) {
    // Normalizar exponentes tipográficos especiales a convencionales
    expr = expr.replaceAll('²', '^2');
    expr = expr.replaceAll('³', '^3');
    expr = expr.replaceAll('⁴', '^4');
    expr = expr.replaceAll('⁵', '^5');
    expr = expr.replaceAll('⁶', '^6');
    expr = expr.replaceAll('⁷', '^7');
    expr = expr.replaceAll('⁸', '^8');
    expr = expr.replaceAll('⁹', '^9');

    // Reemplaza "numero letra" por "numero*letra" (ej. 4x -> 4*x)
    expr = expr.replaceAllMapped(
      RegExp(r'(\d)([a-zA-Z])'),
      (m) => '${m[1]}*${m[2]}',
    );

    // Reemplaza "numero (" por "numero*(" (ej. 3(x) -> 3*(x))
    expr = expr.replaceAllMapped(RegExp(r'(\d)(\()'), (m) => '${m[1]}*${m[2]}');

    // Reemplaza ") numero" por ")*numero" o ") letra" por ")*letra"
    expr = expr.replaceAllMapped(
      RegExp(r'(\))(\d|[a-zA-Z])'),
      (m) => '${m[1]}*${m[2]}',
    );

    return expr;
  }

  /// Constante de error de máquina mínimo razonable
  static const double eps = 1e-12;

  /// Pre-compila una expresión matemática antes de múltiples validaciones
  Expression parseExpression(String expression) {
    try {
      final sanitizedExpr = sanitizeExpression(expression);
      Parser p = Parser();
      return p.parse(sanitizedExpr);
    } catch (e) {
      throw Exception('Error al parsear la expresión "$expression": $e');
    }
  }

  /// Evalúa una función matemática ya compilada [exp] en un punto [x] dado.
  double evaluate(Expression exp, double x) {
    ContextModel cm = ContextModel();
    cm.bindVariable(Variable('x'), Number(x));
    return exp.evaluate(EvaluationType.REAL, cm);
  }

  /// Facilita evaluar sin guardar de forma estricta (usar con precaución en bucles).
  double evaluateString(String expression, double x) {
    return evaluate(parseExpression(expression), x);
  }

  /// Estructura base para el método de Bisección.
  ///
  /// Recibe la [expression] matemática, el intervalo inicial [[a], [b]] y
  /// la [tolerance] (error relativo porcentual) deseado.
  /// Retorna una lista de [BisectionStep] para formar la tabla de resultados.
  List<BisectionStep> bisection({
    required String expression,
    required double a,
    required double b,
    required double tolerance,
    int maxIterations = 100,
  }) {
    List<BisectionStep> steps = [];
    double c = a;
    double cOld;
    double error = double.infinity;

    Expression exp = parseExpression(expression);

    double fa = evaluate(exp, a);
    double fb = evaluate(exp, b);

    // Validar el Teorema de Bolzano
    if (fa * fb > 0) {
      throw Exception(
        'La función no cambia de signo en el intervalo [$a, $b]. Ajuste los valores iniciales.',
      );
    }

    for (int i = 1; i <= maxIterations; i++) {
      cOld = c;
      c = (a + b) / 2; // Punto medio

      double fc = evaluate(exp, c);

      // Calcular el error aproximado relativo porcentual a partir de la segunda iteración
      if (i > 1 && c.abs() > eps) {
        error = ((c - cOld) / c).abs() * 100;
      }

      // Guardar la iteración actual
      steps.add(
        BisectionStep(
          iteration: i,
          a: a,
          b: b,
          c: c,
          // En la primera iteración no hay error relativo aproximado, usamos 100 por convención inicial
          error: i == 1 ? 100.0 : error,
        ),
      );

      // Criterio de paro por tolerancia o si encontramos la raíz exacta
      if (fc.abs() < eps || (i > 1 && error < tolerance)) {
        break;
      }

      // Decidir el nuevo subintervalo
      if (fa * fc < 0) {
        b = c;
      } else {
        a = c;
        fa =
            fc; // Actualizamos f(a) para la siguiente iteración, ya que 'a' cambió
      }
    }

    return steps;
  }

  /// Estructura base para el método de Newton-Raphson.
  List<NewtonStep> newtonRaphson({
    required String expression,
    required String derivativeExpression,
    required double x0,
    required double tolerance,
    int maxIterations = 100,
  }) {
    List<NewtonStep> steps = [];
    double xi = x0;
    double error = 100.0;

    Expression exp = parseExpression(expression);
    Expression derExp = parseExpression(derivativeExpression);

    for (int i = 1; i <= maxIterations; i++) {
      double fxi = evaluate(exp, xi);
      double fpxi = evaluate(derExp, xi);

      if (fpxi.abs() < eps) {
        throw Exception(
          'La derivada es casi cero en x = $xi. El método falla.',
        );
      }

      double xiPlus1 = xi - (fxi / fpxi);

      if (i > 1 && xiPlus1.abs() > eps) {
        error = ((xiPlus1 - xi) / xiPlus1).abs() * 100;
      } else if (i > 1) {
        error = (xiPlus1 - xi).abs() * 100;
      }

      steps.add(
        NewtonStep(
          iteration: i,
          xi: xi,
          fxi: fxi,
          fpxi: fpxi,
          xiPlus1: xiPlus1,
          error: i == 1 ? 100.0 : error,
        ),
      );

      if (fxi.abs() < eps || (i > 1 && error < tolerance)) {
        break;
      }

      xi = xiPlus1;
    }

    return steps;
  }

  /// Estructura base para el método de la Secante.
  List<SecantStep> secant({
    required String expression,
    required double x0,
    required double x1,
    required double tolerance,
    int maxIterations = 100,
  }) {
    List<SecantStep> steps = [];
    double xiMinus1 = x0;
    double xi = x1;
    double error = 100.0;

    Expression exp = parseExpression(expression);

    for (int i = 1; i <= maxIterations; i++) {
      double fxiMinus1 = evaluate(exp, xiMinus1);
      double fxi = evaluate(exp, xi);
      double den = fxi - fxiMinus1;

      if (den.abs() < eps) {
        throw Exception(
          'La diferencia f(xi) - f(xi-1) es casi cero. División por cero.',
        );
      }

      double xiPlus1 = xi - (fxi * (xi - xiMinus1)) / den;

      if (i > 1 && xiPlus1.abs() > eps) {
        error = ((xiPlus1 - xi) / xiPlus1).abs() * 100;
      } else if (i > 1) {
        error = (xiPlus1 - xi).abs() * 100;
      }

      steps.add(
        SecantStep(
          iteration: i,
          xiMinus1: xiMinus1,
          xi: xi,
          fxi: fxi,
          xiPlus1: xiPlus1,
          error: i == 1 ? 100.0 : error,
        ),
      );

      if (fxi.abs() < eps || (i > 1 && error < tolerance)) {
        break;
      }

      xiMinus1 = xi;
      xi = xiPlus1;
    }

    return steps;
  }

  /// Método de la Regla Falsa (Falsa Posición)
  List<FalsePositionStep> falsePosition({
    required String expression,
    required double a,
    required double b,
    required double tolerance,
    int maxIterations = 100,
  }) {
    List<FalsePositionStep> steps = [];
    double cOld;
    double c = a;
    double error = double.infinity;

    Expression exp = parseExpression(expression);

    double fa = evaluate(exp, a);
    double fb = evaluate(exp, b);

    if (fa * fb > 0) {
      throw Exception(
        'La función no cambia de signo en el intervalo [$a, $b]. Ajuste los límites.',
      );
    }

    for (int i = 1; i <= maxIterations; i++) {
      cOld = c;
      // Fórmula de falsa posición
      c = b - (fb * (a - b)) / (fa - fb);

      double fc = evaluate(exp, c);

      if (i > 1 && c.abs() > eps) {
        error = ((c - cOld) / c).abs() * 100;
      }

      steps.add(
        FalsePositionStep(
          iteration: i,
          a: a,
          b: b,
          c: c,
          fa: fa,
          fb: fb,
          fc: fc,
          error: i == 1 ? 100.0 : error,
        ),
      );

      if (fc.abs() < eps || (i > 1 && error < tolerance)) {
        break;
      }

      if (fa * fc < 0) {
        b = c;
        fb = fc;
      } else {
        a = c;
        fa = fc;
      }
    }

    return steps;
  }

  /// Interpolación de Lagrange
  double lagrangeInterpolation({
    required List<double> x,
    required List<double> y,
    required double targetX,
  }) {
    if (x.length != y.length || x.isEmpty) {
      throw Exception(
        'Las listas x e y deben tener el mismo tamaño y no estar vacías.',
      );
    }

    double result = 0.0;
    int n = x.length;

    for (int i = 0; i < n; i++) {
      double term = y[i];
      for (int j = 0; j < n; j++) {
        if (i != j) {
          term = term * (targetX - x[j]) / (x[i] - x[j]);
        }
      }
      result += term;
    }
    return result;
  }

  /// Interpolación Diferencias Divididas de Newton
  double newtonInterpolation({
    required List<double> x,
    required List<double> y,
    required double targetX,
  }) {
    if (x.length != y.length || x.isEmpty) {
      throw Exception(
        'Las listas x e y deben tener el mismo tamaño y no estar vacías.',
      );
    }

    int n = x.length;
    // Crear tabla de diferencias divididas
    List<List<double>> f = List.generate(n, (i) => List.filled(n, 0.0));

    for (int i = 0; i < n; i++) {
      f[i][0] = y[i];
    }

    for (int j = 1; j < n; j++) {
      for (int i = 0; i < n - j; i++) {
        f[i][j] = (f[i + 1][j - 1] - f[i][j - 1]) / (x[i + j] - x[i]);
      }
    }

    // Evaluar polinomio
    double result = f[0][0];
    double term = 1.0;

    for (int j = 1; j < n; j++) {
      term *= (targetX - x[j - 1]);
      result += f[0][j] * term;
    }

    return result;
  }

  /// Regla del Trapecio (Integración Numérica)
  double trapezoidalRule({
    required String expression,
    required double a,
    required double b,
    int n = 100,
  }) {
    if (n <= 0) throw Exception('El número de divisiones n debe ser mayor a 0');
    double h = (b - a) / n;

    Expression exp = parseExpression(expression);
    double result = evaluate(exp, a) + evaluate(exp, b);

    for (int i = 1; i < n; i++) {
      double xi = a + i * h;
      result += 2 * evaluate(exp, xi);
    }

    return (h / 2) * result;
  }

  /// Regla de Simpson 1/3 (Integración Numérica)
  double simpson13Rule({
    required String expression,
    required double a,
    required double b,
    required int n,
  }) {
    if (n <= 0 || n % 2 != 0) {
      throw Exception(
        'El número de divisiones n debe ser un entero par mayor a 0',
      );
    }

    double h = (b - a) / n;
    Expression exp = parseExpression(expression);
    double result = evaluate(exp, a) + evaluate(exp, b);

    for (int i = 1; i < n; i++) {
      double xi = a + i * h;
      if (i % 2 == 0) {
        result += 2 * evaluate(exp, xi); // Pares
      } else {
        result += 4 * evaluate(exp, xi); // Impares
      }
    }

    return (h / 3) * result;
  }

  /// Diferencias Finitas (Derivación Numérica - Aproximación hacia adelante)
  double finiteDifferences({
    required String expression,
    required double x,
    required double h,
  }) {
    if (h.abs() < eps)
      throw Exception('El tamaño de paso h no puede ser cero.');
    Expression exp = parseExpression(expression);
    double fxPlusH = evaluate(exp, x + h);
    double fx = evaluate(exp, x);
    return (fxPlusH - fx) / h;
  }

  /// Diferencias Finitas Centradas (Derivación Numérica - Más precisa)
  double finiteDifferencesCentral({
    required String expression,
    required double x,
    required double h,
  }) {
    if (h.abs() < eps)
      throw Exception('El tamaño de paso h no puede ser cero.');
    Expression exp = parseExpression(expression);
    double fxPlusH = evaluate(exp, x + h);
    double fxMinusH = evaluate(exp, x - h);
    return (fxPlusH - fxMinusH) / (2 * h);
  }
}
