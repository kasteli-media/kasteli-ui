import 'package:flutter/material.dart';

import '../tokens/app_radius.dart';
import 'app_focus.dart';
import '../tokens/app_spacing.dart';

/// Tarjeta-fila con un visual a la izquierda, textos y un accesorio opcional.
///
/// Es la pieza "tipo lista" del design system: un elemento navegable con
/// miniatura. En una app de running, una carrera del historial (miniatura del
/// mapa + distancia/fecha); en un cliente multimedia, un episodio o una emisora
/// (póster/logo + título/subtítulo). De ahí el nombre genérico.
///
/// El [leading] es un Widget cualquiera (imagen, mapa, icono) que se recorta a
/// un cuadrado redondeado de [leadingSize]. Si no hay [leading] se reserva el
/// hueco para que los textos queden alineados con los de otras tarjetas.
///
/// ```dart
/// AppMediaCard(
///   leading: Image.network(posterUrl, fit: BoxFit.cover),
///   title: 'Distancia 5,2 km',
///   subtitle: 'Hoy · 28:14 · 5:25 /km',
///   trailing: const Icon(Icons.chevron_right_rounded),
///   onTap: () => openDetail(),
/// )
/// ```
class AppMediaCard extends StatefulWidget {
  const AppMediaCard({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.leadingSize = 56,
    this.autofocus = false,
  });

  final String title;
  final String? subtitle;

  /// Visual a la izquierda (imagen, mapa, icono). Se recorta a un cuadrado
  /// redondeado de [leadingSize].
  final Widget? leading;

  /// Accesorio a la derecha (chevron, badge, acción…).
  final Widget? trailing;

  final VoidCallback? onTap;
  final double leadingSize;

  /// Se lleva el foco al construirse. En Android TV alguien tiene que abrir el
  /// baile: sin un nodo enfocado, el D-pad no mueve nada.
  final bool autofocus;

  @override
  State<AppMediaCard> createState() => _AppMediaCardState();
}

class _AppMediaCardState extends State<AppMediaCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final leading = widget.leading;
    final subtitle = widget.subtitle;
    final trailing = widget.trailing;

    return Card(
      color: scheme.surfaceContainerHigh,
      margin: EdgeInsets.zero,
      shape: focusedCardShape(context, focused: _focused),
      child: InkWell(
        onTap: widget.onTap,
        autofocus: widget.autofocus,
        onFocusChange: (v) => setState(() => _focused = v),
        borderRadius: AppRadius.brLg,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              SizedBox(
                width: widget.leadingSize,
                height: widget.leadingSize,
                child: ClipRRect(
                  borderRadius: AppRadius.brMd,
                  // El visual es decorativo: el título/subtítulo ya describen
                  // la fila al lector de pantalla.
                  child: ExcludeSemantics(
                    child: leading ??
                        ColoredBox(color: scheme.surfaceContainerHighest),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpacing.sm),
                trailing,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
