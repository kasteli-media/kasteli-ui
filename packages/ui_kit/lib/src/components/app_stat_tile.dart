import 'package:flutter/material.dart';

import '../tokens/app_spacing.dart';

/// Disposición de un [AppStatTile].
enum AppStatOrientation {
  /// Valor encima del label (para destacar una métrica grande).
  vertical,

  /// Label e valor en la misma fila, repartidos (para listas compactas).
  horizontal,
}

/// Métrica destacada: un valor grande con su etiqueta.
///
/// Pieza de presentación pura y agnóstica de negocio (distancia, ritmo, FC,
/// "vistas", "duración"…). El valor ya viene formateado como String para no
/// acoplar el componente a ninguna unidad. Hereda las cifras tabulares del
/// `textTheme`, así que los números no "bailan".
///
/// ```dart
/// AppStatTile(value: '5,2 km', label: 'Distancia')              // vertical
/// AppStatTile(value: '152 bpm', label: 'FC media', icon: Icons.favorite,
///             valueColor: Colors.red,
///             orientation: AppStatOrientation.horizontal)
/// ```
class AppStatTile extends StatelessWidget {
  const AppStatTile({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.valueColor,
    this.orientation = AppStatOrientation.vertical,
  });

  /// Valor ya formateado (incluye unidades si procede).
  final String value;

  /// Etiqueta corta de la métrica. Se muestra en mayúsculas.
  final String label;

  /// Icono opcional junto al valor.
  final IconData? icon;

  /// Color del valor (p. ej. el color de la zona de pulso). Por defecto, el
  /// color de texto del tema.
  final Color? valueColor;

  final AppStatOrientation orientation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueStyle = theme.textTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.bold,
      color: valueColor,
    );
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      letterSpacing: 1.2,
    );

    final valueRow = icon == null
        ? Text(value, style: valueStyle)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: valueColor, size: 24),
              const SizedBox(width: AppSpacing.sm),
              Text(value, style: valueStyle),
            ],
          );

    final content = switch (orientation) {
      AppStatOrientation.vertical => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            valueRow,
            const SizedBox(height: AppSpacing.xs),
            Text(label.toUpperCase(), style: labelStyle),
          ],
        ),
      AppStatOrientation.horizontal => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label.toUpperCase(), style: labelStyle),
            valueRow,
          ],
        ),
    };

    // Un único nodo para lectores de pantalla: "Distancia: 5,20 km".
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: content,
    );
  }
}
