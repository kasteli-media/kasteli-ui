import 'package:flutter/material.dart';

/// Colores semánticos de la app que NO cubre el [ColorScheme] de Material
/// (estados, zonas de ritmo/pulso, etc.). Se expone como [ThemeExtension]
/// para que cambie entre light/dark y se lea con
/// `Theme.of(context).extension<AppPalette>()!`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.success,
    required this.warning,
    required this.info,
    required this.zoneEasy,
    required this.zoneModerate,
    required this.zoneHard,
    required this.zoneMax,
  });

  /// Estados genéricos (reutilizables en cualquier app).
  final Color success;
  final Color warning;
  final Color info;

  /// Específicos de running: zonas de pulso/ritmo.
  final Color zoneEasy;
  final Color zoneModerate;
  final Color zoneHard;
  final Color zoneMax;

  static const light = AppPalette(
    success: Color(0xFF1B873F),
    warning: Color(0xFFB7791F),
    info: Color(0xFF2563EB),
    zoneEasy: Color(0xFF22C55E),
    zoneModerate: Color(0xFFEAB308),
    zoneHard: Color(0xFFF97316),
    zoneMax: Color(0xFFEF4444),
  );

  static const dark = AppPalette(
    success: Color(0xFF4CAF50),
    warning: Color(0xFFFFC107),
    info: Color(0xFF60A5FA),
    zoneEasy: Color(0xFF34D399),
    zoneModerate: Color(0xFFFACC15),
    zoneHard: Color(0xFFFB923C),
    zoneMax: Color(0xFFF87171),
  );

  @override
  AppPalette copyWith({
    Color? success,
    Color? warning,
    Color? info,
    Color? zoneEasy,
    Color? zoneModerate,
    Color? zoneHard,
    Color? zoneMax,
  }) {
    return AppPalette(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      zoneEasy: zoneEasy ?? this.zoneEasy,
      zoneModerate: zoneModerate ?? this.zoneModerate,
      zoneHard: zoneHard ?? this.zoneHard,
      zoneMax: zoneMax ?? this.zoneMax,
    );
  }

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      zoneEasy: Color.lerp(zoneEasy, other.zoneEasy, t)!,
      zoneModerate: Color.lerp(zoneModerate, other.zoneModerate, t)!,
      zoneHard: Color.lerp(zoneHard, other.zoneHard, t)!,
      zoneMax: Color.lerp(zoneMax, other.zoneMax, t)!,
    );
  }
}

/// Acceso cómodo: `context.palette.success`.
extension AppPaletteX on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
