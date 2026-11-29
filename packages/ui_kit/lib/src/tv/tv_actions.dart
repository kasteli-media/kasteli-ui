import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'tv_mode.dart';

/// Botón secundario de una celda (la estrella de favoritos, un "borrar"…) que
/// en televisor **no debe recibir el foco**.
///
/// El mando solo tiene una tecla de acción: si la estrella es un destino más
/// del D-pad, bajar por la lista acaba dejando el foco en ella y OK marca un
/// favorito en vez de abrir el canal (medido en la tele el 21-ago-2026). En
/// táctil no hay foco, así que el botón se comporta igual que siempre.
class TvSkipFocus extends StatelessWidget {
  const TvSkipFocus({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ExcludeFocus(excluding: TvMode.isTv, child: child);
}

/// Da al mando una tecla para la acción secundaria de la celda enfocada, ya que
/// su botón queda fuera del foco ([TvSkipFocus]).
///
/// - **MENÚ/opciones** siempre (si el mando lo trae).
/// - **Flecha derecha** además cuando la celda vive en una lista vertical
///   ([horizontalNeighbours] a `false`): ahí la derecha no lleva a ningún sitio.
///   En una rejilla la derecha es navegación y no se toca.
///
/// Fuera del televisor no envuelve nada.
class TvSecondaryAction extends StatelessWidget {
  const TvSecondaryAction({
    super.key,
    required this.child,
    this.onAction,
    this.horizontalNeighbours = false,
  });

  final Widget child;

  /// Qué hacer al pulsar la tecla. Sin acción, el widget no pinta nada extra.
  final VoidCallback? onAction;

  /// La celda tiene vecinos a izquierda/derecha (rejilla o carril horizontal).
  final bool horizontalNeighbours;

  @override
  Widget build(BuildContext context) {
    final action = onAction;
    if (!TvMode.isTv || action == null) return child;
    return Focus(
      // Manejador, no destino: el foco sigue yendo a la celda; las teclas que
      // ella no consume suben hasta aquí.
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;
        final key = event.logicalKey;
        final hit = key == LogicalKeyboardKey.contextMenu ||
            (!horizontalNeighbours && key == LogicalKeyboardKey.arrowRight);
        if (!hit) return KeyEventResult.ignored;
        action();
        return KeyEventResult.handled;
      },
      child: child,
    );
  }
}
