/// Escala de espaciado base (múltiplos de 4). Úsalo en lugar de números
/// mágicos: `padding: EdgeInsets.all(AppSpacing.md)`.
///
/// Es una escala fija (no cambia con el tema), por eso son const estáticas
/// y no un ThemeExtension. Para algo que varíe entre light/dark, ver
/// [AppPalette].
abstract final class AppSpacing {
  static const double none = 0;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}
