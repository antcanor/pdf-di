import 'dart:math' as math;

/// Escala «redonda» para el eje Y de un gráfico.
///
/// Elige un paso de 1, 2, 2,5 o 5 por una potencia de 10 (100, 250, 500,
/// 1000, 2500...) para que las marcas sean fáciles de leer, y un máximo que
/// es el primer múltiplo del paso que cubre el valor mayor.
class AxisScale {
  const AxisScale._(this.step, this.max);

  factory AxisScale.nice(double maxValue, {int targetTicks = 6}) {
    if (maxValue <= 0 || maxValue.isNaN) return const AxisScale._(1, 1);
    final rough = maxValue / targetTicks;
    final magnitude = math
        .pow(10, (math.log(rough) / math.ln10).floor())
        .toDouble();
    final residual = rough / magnitude;
    final nice = residual <= 1
        ? 1.0
        : residual <= 2
        ? 2.0
        : residual <= 2.5
        ? 2.5
        : residual <= 5
        ? 5.0
        : 10.0;
    final step = nice * magnitude;
    final max = (maxValue / step).ceil() * step;
    return AxisScale._(step, max);
  }

  final double step;
  final double max;

  /// Marcas desde 0 hasta [max], ambas incluidas.
  List<double> get ticks => [
    for (var i = 0; i <= (max / step).round(); i++) i * step,
  ];
}
