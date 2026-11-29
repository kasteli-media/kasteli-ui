import 'package:flutter/material.dart';

/// Cabecera de una sección de contenido: título en mayúsculas con tracking y,
/// opcionalmente, una acción a la derecha ("Ver todo", un icono…).
///
/// Da ritmo y jerarquía a pantallas que si no son "una lista de cosas sueltas".
/// Agnóstica de negocio: vale para "OBJETIVO", "ÚLTIMAS CARRERAS",
/// "CONTINUAR VIENDO", etc.
///
/// ```dart
/// AppSectionHeader(
///   title: 'Últimas carreras',
///   action: TextButton(onPressed: ..., child: const Text('Ver todo')),
/// )
/// ```
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({super.key, required this.title, this.action});

  final String title;

  /// Widget de acción opcional alineado a la derecha (botón, icono…).
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title.toUpperCase(),
          style: theme.textTheme.labelMedium?.copyWith(
            letterSpacing: 1.2,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        ?action,
      ],
    );
  }
}
