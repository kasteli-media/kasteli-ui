import 'package:flutter/material.dart';

import '../tokens/app_spacing.dart';

/// Variantes visuales del botón. La app NUNCA usa FilledButton/OutlinedButton
/// directamente: usa [AppButton] para que el estilo sea consistente y se
/// pueda evolucionar en un único sitio.
enum AppButtonVariant { primary, secondary, text }

/// Botón reutilizable y customizable del design system.
///
/// - [variant]: primary (relleno), secondary (contorno) o text.
/// - [loading]: muestra spinner y deshabilita el tap.
/// - [icon]: icono opcional a la izquierda del texto.
/// - [expand]: ocupa todo el ancho disponible (por defecto true).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = loading ? null : onPressed;

    final child = loading
        ? const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : _content();

    final button = switch (variant) {
      AppButtonVariant.primary =>
        FilledButton(onPressed: effectiveOnPressed, child: child),
      AppButtonVariant.secondary =>
        OutlinedButton(onPressed: effectiveOnPressed, child: child),
      AppButtonVariant.text =>
        TextButton(onPressed: effectiveOnPressed, child: child),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }

  Widget _content() {
    if (icon == null) return Text(label);
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: AppSpacing.sm),
        Text(label),
      ],
    );
  }
}
