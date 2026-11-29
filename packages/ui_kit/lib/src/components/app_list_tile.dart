import 'package:flutter/material.dart';

import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';

/// Fila de lista compacta y plana (sin superficie elevada): visual a la
/// izquierda, título + subtítulo y un accesorio a la derecha. Pensada para ir
/// **dentro** de un [AppCard] o una lista; para una tarjeta-fila con relieve y
/// miniatura usa `AppMediaCard`.
///
/// Agnóstica de negocio: una sesión de un plan, una fila de ajustes, un ítem de
/// menú… El [leading] suele ser un icono o un pequeño contenedor.
///
/// ```dart
/// AppListTile(
///   leading: const Icon(Icons.directions_run_rounded),
///   title: 'Rodaje suave',
///   subtitle: '20 min',
///   trailing: Icon(done ? Icons.check_circle : Icons.circle_outlined),
///   onTap: toggle,
/// )
/// ```
class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.dim = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Atenúa el contenido (p. ej. una sesión ya completada o deshabilitada).
  final bool dim;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final opacity = dim ? 0.5 : 1.0;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.brSm,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.sm,
          horizontal: AppSpacing.md,
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              // Icono decorativo: el título/subtítulo describen la fila.
              ExcludeSemantics(child: Opacity(opacity: opacity, child: leading!)),
              const SizedBox(width: AppSpacing.lg),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface.withValues(alpha: opacity),
                      decoration: dim ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant.withValues(alpha: opacity),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: AppSpacing.sm),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}
