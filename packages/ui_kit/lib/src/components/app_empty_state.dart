import 'package:flutter/material.dart';

import '../tokens/app_spacing.dart';

/// Estado vacío consistente: icono grande tenue, título, mensaje y una acción
/// opcional. Para cuando una lista/pantalla aún no tiene datos.
///
/// Centraliza el "no hay nada todavía" para que todas las pantallas lo resuelvan
/// igual (mismo tono, mismo espaciado), en vez de improvisar un Column distinto
/// cada vez. Agnóstico de negocio.
///
/// ```dart
/// AppEmptyState(
///   icon: Icons.directions_run_rounded,
///   title: 'Sin carreras todavía',
///   message: 'Sal a correr y aquí verás tu historial.',
///   action: AppButton(label: 'Empezar carrera', onPressed: ...),
/// )
/// ```
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;

  /// Texto secundario explicativo (opcional).
  final String? message;

  /// Acción opcional (típicamente un [AppButton]) bajo el mensaje.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 56,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: AppSpacing.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
