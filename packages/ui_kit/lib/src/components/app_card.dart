import 'package:flutter/material.dart';

import '../tokens/app_spacing.dart';
import 'app_focus.dart';

/// Tarjeta contenedora del design system: padding y radio consistentes,
/// con tap opcional. Envuelve un [Card] de Material pero centraliza el
/// estilo para que toda la app comparta la misma superficie.
class AppCard extends StatefulWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.color,
    this.autofocus = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;

  /// Se lleva el foco al construirse (navegación con mando: ver [AppFocusRing]).
  final bool autofocus;

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: widget.color ?? scheme.surfaceContainerHigh,
      shape: focusedCardShape(context, focused: _focused),
      child: InkWell(
        onTap: widget.onTap,
        autofocus: widget.autofocus,
        onFocusChange: (v) => setState(() => _focused = v),
        child: Padding(padding: widget.padding, child: widget.child),
      ),
    );
  }
}
