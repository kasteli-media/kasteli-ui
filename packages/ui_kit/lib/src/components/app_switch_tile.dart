import 'package:flutter/material.dart';

import 'app_list_tile.dart';

/// Fila con un interruptor a la derecha. Tocar cualquier parte de la fila
/// alterna el valor. Construida sobre [AppListTile] para compartir el layout
/// (visual + título + subtítulo). Pieza típica de pantallas de ajustes.
///
/// ```dart
/// AppSwitchTile(
///   leading: const Icon(Icons.notifications_rounded),
///   title: 'Recordatorio diario',
///   subtitle: 'Cada día a las 18:00',
///   value: enabled,
///   onChanged: (v) => setState(() => enabled = v),
/// )
/// ```
class AppSwitchTile extends StatelessWidget {
  const AppSwitchTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppListTile(
      leading: leading,
      title: title,
      subtitle: subtitle,
      onTap: () => onChanged(!value),
      trailing: Switch(value: value, onChanged: onChanged),
    );
  }
}
