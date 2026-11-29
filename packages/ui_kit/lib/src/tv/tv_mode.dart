import 'package:flutter/services.dart';

/// ¿Estamos en un televisor (Android TV / Fire TV) en vez de un móvil?
///
/// Lo pregunta al lado nativo una sola vez al arrancar. Importa porque la
/// navegación cambia por completo: en TV hay que **dejar el foco puesto** al
/// abrir cada lista (sin un nodo enfocado el D-pad no mueve nada) y pintar un
/// anillo de foco bien visible; en táctil las dos cosas sobran y afean.
///
/// Fuera de Android (Windows) o si el canal no responde, queda en `false`.
abstract final class TvMode {
  static const _channel = MethodChannel('ui_kit/device');

  static bool _isTv = false;

  /// `true` solo en televisores. Léelo desde `build`: es un valor ya resuelto.
  static bool get isTv => _isTv;

  /// Resuelve [isTv]. Llamar una vez antes de `runApp`.
  static Future<void> detect() async {
    try {
      _isTv = await _channel.invokeMethod<bool>('isTv') ?? false;
    } on Exception {
      _isTv = false; // plataforma sin puente: se asume móvil/escritorio
    } on Error {
      _isTv = false;
    }
  }

  /// Para tests: fija el modo sin pasar por el canal nativo.
  static void debugSetIsTv(bool value) => _isTv = value;
}

/// ¿Debe este elemento llevarse el foco al abrir la lista?
///
/// Solo el primero y solo en televisor: en móvil dejaría un anillo de foco
/// puesto sin que nadie lo haya pedido.
bool tvAutofocus(int index) => TvMode.isTv && index == 0;
