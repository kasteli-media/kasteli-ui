import 'package:flutter/material.dart';

import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';

/// Barra de progreso lineal redondeada del design system, con una fila de
/// etiquetas opcional encima (texto a la izquierda, valor a la derecha).
///
/// Centraliza el patrón "ClipRRect + LinearProgressIndicator" para que todas
/// las barras compartan grosor, radio y colores. Agnóstica de negocio: progreso
/// de un objetivo de carrera, de un plan de entrenamiento, de una descarga…
///
/// ```dart
/// AppProgressBar(value: 0.4, label: 'Objetivo', trailing: '2 / 5 km')
/// AppProgressBar(value: null) // indeterminada
/// ```
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    this.label,
    this.trailing,
    this.color,
    this.minHeight = 8,
  });

  /// Progreso 0..1, o `null` para una barra indeterminada (animada).
  final double? value;

  /// Etiqueta a la izquierda, sobre la barra (opcional).
  final String? label;

  /// Texto a la derecha, sobre la barra (opcional): "2 / 5 km", "40 %"…
  final String? trailing;

  /// Color de la barra; por defecto el primario del tema.
  final Color? color;

  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null || trailing != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label ?? '', style: labelStyle),
              if (trailing != null)
                Text(
                  trailing!,
                  style: labelStyle?.copyWith(fontWeight: FontWeight.w600),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        Semantics(
          value: value == null ? null : '${(value! * 100).round()} %',
          child: ClipRRect(
            borderRadius: AppRadius.brSm,
            child: LinearProgressIndicator(
              value: value,
              minHeight: minHeight,
              color: color,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ),
      ],
    );
  }
}
