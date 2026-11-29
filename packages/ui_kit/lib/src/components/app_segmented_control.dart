import 'package:flutter/material.dart';

import '../tokens/app_spacing.dart';

/// Selector de una opción entre varias, estilo "segmentos" (chips).
///
/// Genérico en [T]: sirve para cualquier conjunto de opciones, no solo strings.
/// El estilo (relleno rojo al seleccionar, borde sutil al no, sin checkmark) lo
/// pone el `chipTheme` del tema — aquí solo se compone la lógica.
///
/// Por eso es 100% reutilizable entre apps: en una app de running selecciona el
/// tipo de objetivo; en un cliente multimedia, "Películas / Series / Radio".
///
/// ```dart
/// enum Media { movies, series, radio }
///
/// AppSegmentedControl<Media>(
///   values: Media.values,
///   selected: current,
///   labelBuilder: (m) => switch (m) {
///     Media.movies => 'Películas',
///     Media.series => 'Series',
///     Media.radio => 'Radio',
///   },
///   onChanged: (m) => setState(() => current = m),
/// )
/// ```
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.values,
    required this.selected,
    required this.labelBuilder,
    required this.onChanged,
    this.spacing = AppSpacing.sm,
    this.iconBuilder,
  });

  /// Opciones disponibles, en el orden en que se muestran.
  final List<T> values;

  /// Opción actualmente seleccionada (debe estar en [values]).
  final T selected;

  /// Texto a mostrar para cada opción.
  final String Function(T value) labelBuilder;

  /// Notifica la nueva selección al tocar un segmento.
  final ValueChanged<T> onChanged;

  /// Separación horizontal/vertical entre segmentos.
  final double spacing;

  /// Icono opcional por opción (a la izquierda del texto).
  final IconData? Function(T value)? iconBuilder;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: [
        for (final value in values)
          ChoiceChip(
            label: Text(labelBuilder(value)),
            avatar: _avatar(context, value),
            selected: value == selected,
            onSelected: (_) => onChanged(value),
          ),
      ],
    );
  }

  Widget? _avatar(BuildContext context, T value) {
    final icon = iconBuilder?.call(value);
    if (icon == null) return null;
    final selectedNow = value == selected;
    final scheme = Theme.of(context).colorScheme;
    return Icon(
      icon,
      size: 18,
      color: selectedNow ? scheme.onPrimary : scheme.onSurfaceVariant,
    );
  }
}
