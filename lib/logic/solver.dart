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

  /// Evalúa una función matemática [expression] en un punto [x] dado.
  double evaluate(String expression, double x) {
    try {
      final sanitizedExpr = sanitizeExpression(expression);
      Parser p = Parser();
      Expression exp = p.parse(sanitizedExpr);
      ContextModel cm = ContextModel();
      cm.bindVariable(Variable('x'), Number(x));

      // Evaluamos la expresión de forma real
      double result = exp.evaluate(EvaluationType.REAL, cm);

      // Manejar casos donde el resultado puede ser NaN o infinito dependiendo de la función
      return result;
    } catch (e) {
      throw Exception('Error al evaluar la expresión "$expression": $e');
    }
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

    double fa = evaluate(expression, a);
    double fb = evaluate(expression, b);

    // Validar el Teorema de Bolzano
    if (fa * fb >= 0) {
      throw Exception(
        'La función no cambia de signo en el intervalo [$a, $b]. Ajuste los valores iniciales.',
      );
    }

    for (int i = 1; i <= maxIterations; i++) {
      cOld = c;
      c = (a + b) / 2; // Punto medio

      double fc = evaluate(expression, c);

      // Calcular el error aproximado relativo porcentual a partir de la segunda iteración
      if (i > 1 && c != 0) {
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
      if (fc == 0 || (i > 1 && error < tolerance)) {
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

    for (int i = 1; i <= maxIterations; i++) {
      double fxi = evaluate(expression, xi);
      double fpxi = evaluate(derivativeExpression, xi);

      if (fpxi == 0) {
        throw Exception('La derivada es cero en x = $xi. El método falla.');
      }

      double xiPlus1 = xi - (fxi / fpxi);

      if (i > 1 && xiPlus1 != 0) {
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

      if (fxi == 0 || (i > 1 && error < tolerance)) {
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

    for (int i = 1; i <= maxIterations; i++) {
      double fxiMinus1 = evaluate(expression, xiMinus1);
      double fxi = evaluate(expression, xi);
      double den = fxi - fxiMinus1;

      if (den == 0) {
        throw Exception(
          'La diferencia f(xi) - f(xi-1) es cero. División por cero.',
        );
      }

      double xiPlus1 = xi - (fxi * (xi - xiMinus1)) / den;

      if (i > 1 && xiPlus1 != 0) {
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

      if (fxi == 0 || (i > 1 && error < tolerance)) {
        break;
      }

      xiMinus1 = xi;
      xi = xiPlus1;
    }

    return steps;
  }
}
