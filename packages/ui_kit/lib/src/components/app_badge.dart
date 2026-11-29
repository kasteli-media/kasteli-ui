import 'package:flutter/material.dart';

import '../tokens/app_radius.dart';
import '../tokens/app_palette.dart';
import '../tokens/app_spacing.dart';

/// Tono semántico de un [AppBadge]. Determina el color del texto y del fondo
/// (una versión tenue del mismo color).
enum AppBadgeTone { neutral, brand, success, warning, danger }

/// Etiqueta-pastilla compacta para estados y marcas: "Alcanzado", "Nuevo",
/// "Pendiente"… Texto sobre un fondo tintado tenue del mismo color, con un
/// icono opcional. Agnóstico de negocio.
///
/// ```dart
/// AppBadge(label: 'Alcanzado', tone: AppBadgeTone.success, icon: Icons.check)
/// AppBadge(label: 'Objetivo: 5,00 km', tone: AppBadgeTone.brand)
/// ```
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    this.tone = AppBadgeTone.neutral,
    this.icon,
  });

  final String label;
  final AppBadgeTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>();
    final scheme = theme.colorScheme;

    final color = switch (tone) {
      AppBadgeTone.neutral => scheme.onSurfaceVariant,
      AppBadgeTone.brand => scheme.primary,
      AppBadgeTone.success => palette?.success ?? Colors.green,
      AppBadgeTone.warning => palette?.warning ?? Colors.orange,
      AppBadgeTone.danger => palette?.zoneMax ?? Colors.red,
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: AppRadius.brSm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
