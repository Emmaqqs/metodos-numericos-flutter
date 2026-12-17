# Métodos numéricos

**¿Por qué dos métodos llegan a la misma raíz en cantidades distintas de pasos?** Esta aplicación en Flutter permite seguir cada aproximación, cambiar los datos de entrada y contrastar los resultados con una gráfica.

## Un ejemplo para empezar

Abre [Bisección](lib/screens/bisection_screen.dart). Los valores iniciales ya incluyen la función $f(x) = x^3 - x - 2$, el intervalo $[1, 2]$ y una tolerancia de `0.001`.

En el extremo izquierdo la función vale −2 y en el derecho vale 4. Cada paso evalúa el punto medio y conserva el lado donde cambia el signo.

| Paso | Intervalo de entrada | Punto medio | Signo de la función en ese punto |
| --- | --- | --- | --- |
| 1 | [1, 2] | 1.5 | Negativo |
| 2 | [1.5, 2] | 1.75 | Positivo |
| 3 | [1.5, 1.75] | 1.625 | Positivo |

La raíz está cerca de **1.52138**. Prueba después [Newton](lib/screens/newton_screen.dart) y [secante](lib/screens/secant_screen.dart) con la misma función. Fíjate en cómo eligen el siguiente punto y en qué momento se detienen.

Hay un detalle importante al comparar las tablas. En [el cálculo de bisección](lib/logic/solver.dart) el error se mide con la distancia absoluta entre puntos medios consecutivos. Newton y secante calculan un cambio porcentual cuando el denominador lo permite. Usar el mismo número como tolerancia en las tres pantallas puede dar criterios de parada diferentes.

## Otras exploraciones

- **Interpolación.** Compara [Lagrange](lib/screens/lagrange_screen.dart) y [Newton](lib/screens/newton_interpolation_screen.dart) con una misma tabla de puntos.
- **Integración.** Cambia el número de divisiones y compara [trapecios](lib/screens/trapezoidal_screen.dart) con [Simpson](lib/screens/simpson_screen.dart).
- **Fractales.** Explora la repetición de una regla geométrica en el [árbol](lib/screens/fractal_tree_screen.dart) y el [copo de Koch](lib/screens/koch_snowflake_screen.dart).

La lógica numérica está en [solver.dart](lib/logic/solver.dart). Las pantallas de Flutter se encargan de capturar los valores, presentar las fórmulas y mostrar los resultados.

## Ejecutar la versión web

Este proyecto académico usa Flutter y una versión de Dart compatible con `^3.11.1`. Con Chrome y el soporte web de Flutter disponibles, ejecuta desde la raíz del proyecto.

```sh
flutter pub get
flutter run -d chrome
```

<details>
<summary>English overview</summary>

Follow the intermediate steps of a numerical method in Flutter. Start with the default cubic in the bisection screen, then try Newton and secant on the same equation. Pay attention to how each solver defines its stopping criterion. Other screens cover interpolation, integration and fractal geometry.

</details>
