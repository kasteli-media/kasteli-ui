import 'package:flutter/material.dart';

import '../tokens/app_palette.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';

/// Fábrica del tema de la app. Todo el look&feel se deriva de un único
/// color semilla + los tokens del design system, de modo que cambiar la
/// marca es cambiar [seed] (y, para el modo oscuro, las superficies de abajo).
///
/// Estética actual: dark-first estilo "Netflix" — negros en capas con un rojo
/// vivo de acento (heredada de XStream).
///
/// Uso en la app:
/// ```dart
/// MaterialApp(
///   theme: AppTheme.light(),
///   darkTheme: AppTheme.dark(),
/// )
/// ```
abstract final class AppTheme {
  /// Color de marca — rojo vivo. Cambiar esto reseed-ea todo el tema.
  static const Color seed = Color(0xFFE50914);

  // Superficies del modo oscuro (negros en capas, estilo XStream).
  static const Color _bg = Color(0xFF0F0F0F); // fondo de la app
  static const Color _surface1 = Color(0xFF1A1A1A); // barras / contenedores
  static const Color _surface2 = Color(0xFF2A2A2A); // cards / superficies altas
  static const Color _outline = Color(0xFF2A2A2A); // bordes sutiles
  static const Color _textMuted = Color(0xFFB3B3B3); // texto secundario (gris)

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    var colorScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );

    // En oscuro forzamos los negros en capas y el rojo de marca, que el
    // tonal-spot de Material no reproduce por sí solo.
    if (isDark) {
      colorScheme = colorScheme.copyWith(
        primary: seed,
        onPrimary: Colors.white,
        // `secondary`/`tertiary` los deriva Material del seed rojo y salen
        // como tonos turbios (marrón/azul) que se cuelan en chips, switches,
        // etc. Los anclamos a la marca para que nada se escape de la paleta.
        secondary: seed,
        onSecondary: Colors.white,
        secondaryContainer: _surface2,
        onSecondaryContainer: Colors.white,
        tertiary: seed,
        onTertiary: Colors.white,
        tertiaryContainer: _surface2,
        onTertiaryContainer: Colors.white,
        surface: _bg,
        onSurface: Colors.white,
        surfaceContainerLowest: _bg,
        surfaceContainerLow: _surface1,
        surfaceContainer: _surface1,
        surfaceContainerHigh: _surface2,
        surfaceContainerHighest: _surface2,
        onSurfaceVariant: _textMuted,
        outline: _outline,
        outlineVariant: _outline,
      );
    }

    final palette = isDark ? AppPalette.dark : AppPalette.light;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      extensions: [palette],
      textTheme: _textTheme(colorScheme),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: isDark ? _surface1 : null,
        foregroundColor: isDark ? Colors.white : null,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: isDark ? _surface2 : null,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brLg,
          side: isDark ? const BorderSide(color: _outline) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.brSm),
          minimumSize: const Size.fromHeight(52),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.brSm),
          minimumSize: const Size.fromHeight(52),
        ),
      ),
      // Chips on-brand: seleccionado = rojo de marca con texto blanco,
      // sin checkmark; no seleccionado = superficie alta con borde sutil.
      // Antes cogían `secondaryContainer` (marrón turbio del seed rojo).
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? _surface2 : null,
        selectedColor: seed,
        checkmarkColor: Colors.white,
        showCheckmark: false,
        labelStyle: TextStyle(
          color: isDark ? _textMuted : null,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        side: isDark ? const BorderSide(color: _outline) : null,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.brSm),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
      ),
      // Campos de texto consistentes: relleno sutil, sin línea inferior, foco
      // en el rojo de marca.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? _surface1 : null,
        border: OutlineInputBorder(
          borderRadius: AppRadius.brSm,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.brSm,
          borderSide: isDark
              ? const BorderSide(color: _outline)
              : BorderSide.none,
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppRadius.brSm,
          borderSide: BorderSide(color: seed, width: 2),
        ),
        labelStyle: TextStyle(color: isDark ? _textMuted : null),
      ),
      // Pestañas y barra inferior: con el mando el foco puede pararse aquí y
      // el overlay por defecto es casi invisible en una tele. Un velo de marca
      // deja claro qué se activa al pulsar OK (en táctil no hay foco, así que
      // solo cambia el color del "pulsado").
      tabBarTheme: TabBarThemeData(overlayColor: _focusOverlay),
      navigationBarTheme: NavigationBarThemeData(overlayColor: _focusOverlay),
      // Los botones de icono son la barra del reproductor: con el mando hay que
      // ver cuál está elegido antes de pulsar OK.
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          overlayColor: _focusOverlay,
          // A tres metros un velo translúcido no se ve: el botón enfocado se
          // pinta rojo entero. En táctil no hay foco, así que no cambia nada.
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return seed.withValues(alpha: 0.9);
            }
            return null;
          }),
        ),
      ),
    );
  }

  /// Velo rojo translúcido para el estado enfocado (mando) y el pulsado.
  static final WidgetStateProperty<Color?> _focusOverlay =
      WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.focused)) {
          return seed.withValues(alpha: 0.32);
        }
        if (states.contains(WidgetState.pressed)) {
          return seed.withValues(alpha: 0.16);
        }
        return null;
      });

  /// Tipografía del design system. Hornea cifras tabulares + tracking ajustado
  /// en los estilos grandes (cronómetro, métricas) para que no haya que repetir
  /// `.copyWith(fontFeatures: ...)` en cada pantalla.
  static TextTheme _textTheme(ColorScheme scheme) {
    final base =
        (scheme.brightness == Brightness.dark
                ? Typography.material2021().white
                : Typography.material2021().black)
            .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
    const tabular = [FontFeature.tabularFigures()];
    return base.copyWith(
      displayLarge: base.displayLarge?.copyWith(
        fontFeatures: tabular,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.5,
      ),
      displayMedium: base.displayMedium?.copyWith(
        fontFeatures: tabular,
        fontWeight: FontWeight.w700,
        letterSpacing: -1,
      ),
      headlineLarge: base.headlineLarge?.copyWith(
        fontFeatures: tabular,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontFeatures: tabular,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
