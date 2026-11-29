import 'package:flutter/material.dart';

import '../tokens/app_spacing.dart';

/// Una barra del [AppBarChart].
class AppBarChartBar {
  const AppBarChartBar({required this.label, required this.value, this.highlight = false});
  final String label;
  final double value;

  /// Resalta esta barra (p.ej. la semana actual) con el color de marca.
  final bool highlight;
}

/// Gráfico de barras vertical, simple y sin dependencias: normaliza al valor
/// máximo y pinta una barra por entrada con su etiqueta debajo. Agnóstico de
/// negocio (volumen semanal, lo que sea). Dibujado con cajas del tema, así que
/// hereda la marca.
///
/// ```dart
/// AppBarChart(
///   bars: [
///     AppBarChartBar(label: 'L1', value: 12),
///     AppBarChartBar(label: 'L2', value: 20, highlight: true),
///   ],
/// )
/// ```
class AppBarChart extends StatelessWidget {
  const AppBarChart({super.key, required this.bars, this.height = 120});

  final List<AppBarChartBar> bars;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final maxValue = bars.fold<double>(
      0,
      (m, b) => b.value > m ? b.value : m,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final bar in bars)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: _Bar(
                      // Fracción 0..1; un mínimo visible si hay valor.
                      fraction: maxValue == 0
                          ? 0
                          : (bar.value == 0 ? 0 : (bar.value / maxValue)),
                      color: bar.highlight
                          ? scheme.primary
                          : scheme.surfaceContainerHighest,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            for (final bar in bars)
              Expanded(
                child: Text(
                  bar.label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: bar.highlight
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.fraction, required this.color});
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: FractionallySizedBox(
        heightFactor: fraction.clamp(0.0, 1.0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
          child: const SizedBox(width: double.infinity),
        ),
      ),
    );
  }
}
