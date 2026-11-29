import 'package:flutter/material.dart';

import '../tokens/app_radius.dart';

/// Anillo de foco para navegación con **mando a distancia o teclado**.
///
/// En móvil no se ve nunca (el táctil no deja foco); en Android TV es lo único
/// que dice al usuario dónde está parado el D-pad, así que es deliberadamente
/// grueso y del color de marca en vez del realce tenue de Material.
///
/// Es presentacional puro: quien lo usa decide cuándo hay foco (normalmente el
/// `onFocusChange` del `InkWell` que ya envuelve al elemento), de modo que no
/// añade un segundo nodo de foco al árbol y el D-pad sigue necesitando una sola
/// pulsación por elemento.
class AppFocusRing extends StatelessWidget {
  const AppFocusRing({
    super.key,
    required this.focused,
    required this.child,
    this.radius = AppRadius.brMd,
  });

  final bool focused;
  final Widget child;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: focused ? Theme.of(context).colorScheme.primary : Colors.transparent,
          width: focusRingWidth,
        ),
      ),
      child: child,
    );
  }
}

/// Grosor del anillo de foco. A distancia de sofá un borde de 1-2 px no se ve.
const double focusRingWidth = 3;

/// Forma de una tarjeta enfocada: el mismo radio de siempre con el anillo de
/// marca. Devuelve `null` si no hay foco para que el `Card` herede el tema.
ShapeBorder? focusedCardShape(
  BuildContext context, {
  required bool focused,
  BorderRadius radius = AppRadius.brLg,
}) {
  if (!focused) return null;
  return RoundedRectangleBorder(
    borderRadius: radius,
    side: BorderSide(color: Theme.of(context).colorScheme.primary, width: focusRingWidth),
  );
}
