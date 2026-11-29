/// desktop_window — ventana flotante y marco propio en escritorio (Windows / WSLg).
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

/// "Ventana flotante" en escritorio **Windows** (y en el build de Linux en WSLg).
///
/// Flutter (stable) solo tiene UNA ventana por proceso, así que aquí el flotante
/// NO es Picture-in-Picture del SO (eso es Android, vía `simple_pip_mode` en
/// [video_player_page.dart]). En Windows se encoge la única ventana de la app a
/// un mini-reproductor en la esquina y siempre encima; al salir se restaura al
/// tamaño/posición previos.
///
/// En WSLg la ventana va por Wayland y el cliente no puede ponerse encima
/// (medido: `_NET_WM_STATE` vacío incluso por X11). Pero WSLg la pinta como una
/// ventana normal de Windows (`msrdc`, título «xstream (Ubuntu)»), así que eso se
/// hace desde fuera: Win32 por `powershell.exe` vía interop. Medido: queda topmost.
/// Solo eso: ni tamaño (no le llega a GTK y el vídeo sale recortado) ni posición
/// (WSLg sigue creyéndola en el sitio viejo y los clics dejan de llegar). El tamaño
/// lo pone la app y se coloca arrastrando el vídeo (`DragToMoveArea`), que pasa
/// por el compositor y sí lo entiende.
class WindowsFloat {
  WindowsFloat._();

  static Rect? _restore; // bounds antes de flotar, para restaurar al salir
  /// Flotando o no. Lo escucha [WslWindowFrame] para quitar su franja.
  static final floating = ValueNotifier(false);
  static bool get active => floating.value;

  static bool get _wsl =>
      Platform.isLinux && Platform.environment.containsKey('WSL_DISTRO_NAME');

  static bool get supported => Platform.isWindows || _wsl;

  /// En WSLg la app va sin la cabecera gris de GTK y pinta la suya ([WslWindowFrame]).
  static bool get frameless => _wsl;

  /// Inicializa `window_manager`. Idempotente y **no-op donde no hay flotante**.
  /// Llamar en `main()` después de `WidgetsFlutterBinding.ensureInitialized()`
  /// y antes de `runApp`.
  static Future<void> ensureInitialized() async {
    if (!supported) return;
    await windowManager.ensureInitialized();
    if (frameless) await windowManager.setTitleBarStyle(TitleBarStyle.hidden);
  }

  /// Encoge la ventana a un mini-reproductor ([size], 480×270 por defecto)
  /// siempre encima del resto: en Windows a la esquina inferior derecha; en
  /// WSLg se queda donde está.
  static Future<void> enter({Size size = const Size(480, 270)}) async {
    if (!supported) return;
    // Si ya flota (p. ej. al cambiar solo de tamaño), se conserva el tamaño
    // de antes de flotar para restaurar a él.
    if (!active) _restore = await windowManager.getBounds();
    if (_wsl) {
      floating.value = true;
      await windowManager.setSize(size);
      await _ps(topmost: true);
      return;
    }
    await windowManager.setAlwaysOnTop(true);
    await windowManager.setSize(size);
    await windowManager.setAlignment(Alignment.bottomRight);
    floating.value = true;
  }

  /// Restaura la ventana al tamaño/posición que tenía antes de flotar.
  static Future<void> exit() async {
    if (!supported) return;
    if (_wsl) {
      final r = _restore;
      if (r != null) await windowManager.setSize(r.size);
      await _ps(topmost: false);
      floating.value = false;
      return;
    }
    await windowManager.setAlwaysOnTop(false);
    final r = _restore;
    if (r != null) await windowManager.setBounds(r);
    floating.value = false;
  }

  /// Ejecuta [_script] en Windows. Devuelve la salida o '' si algo falla.
  static Future<String> _ps({required bool topmost}) async {
    final title = '${_title()} (${Platform.environment['WSL_DISTRO_NAME']})';
    final script = _script
        .replaceAll('__AFTER__', topmost ? '-1' : '-2')
        .replaceAll('__TITLE__', title.replaceAll("'", "''"));
    try {
      final r = await Process.run(_powershell, _psArgs(script));
      return (r.stdout as String).trim();
    } catch (_) {
      return '';
    }
  }

  /// Que Windows no apague la pantalla mientras suena un vídeo. En WSLg el
  /// bloqueo que pide el reproductor (wakelock_plus → D-Bus) se queda en Linux y
  /// Windows apagaba la pantalla a mitad del partido. Se pide desde Windows con
  /// `SetThreadExecutionState`, que vale mientras viva el proceso: un PowerShell
  /// que espera en su entrada estándar. Al soltarlo (o si la app muere y se cierra
  /// la tubería) termina y Windows vuelve a poder apagarla. No-op fuera de WSLg.
  static Process? _awake;
  static Future<void> keepScreenOn(bool on) async {
    if (!_wsl) return;
    if (!on) {
      _awake?.kill();
      _awake = null;
      return;
    }
    if (_awake != null) return;
    try {
      _awake = await Process.start(_powershell, _psArgs(_awakeScript));
    } catch (_) {}
  }

  // ES_CONTINUOUS | ES_SYSTEM_REQUIRED | ES_DISPLAY_REQUIRED.
  static const _awakeScript = r'''
Add-Type @"
using System; using System.Runtime.InteropServices;
public class XsAwake { [DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint f); }
"@
[void][XsAwake]::SetThreadExecutionState(0x80000003)
[void][Console]::In.ReadLine()
''';

  /// Título de la ventana GTK (lo fija el runner de Linux: el nombre del binario).
  static String _title() => Platform.resolvedExecutable.split('/').last;

  // SWP_NOSIZE | SWP_NOMOVE | SWP_NOACTIVATE: solo el orden (topmost o no).
  static const _script = r'''
Add-Type @"
using System; using System.Text; using System.Runtime.InteropServices;
public class XsFloat {
 delegate bool P(IntPtr h, IntPtr l);
 [DllImport("user32.dll")] static extern bool EnumWindows(P p, IntPtr l);
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
 [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int cx, int cy, uint f);
 public static IntPtr Find(string t) {
   IntPtr f = IntPtr.Zero;
   EnumWindows((h,l) => { var sb = new StringBuilder(256); GetWindowText(h, sb, 256); if (sb.ToString() == t) { f = h; return false; } return true; }, IntPtr.Zero);
   return f;
 }
}
"@
$h = [XsFloat]::Find('__TITLE__')
if ($h -ne [IntPtr]::Zero) { [void][XsFloat]::SetWindowPos($h, [IntPtr](__AFTER__), 0, 0, 0, 0, 0x0013) }
''';
}

const _powershell =
    '/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe';

/// `-EncodedCommand` para no pelear con las comillas al cruzar el interop.
List<String> _psArgs(String script) {
  final utf16 = <int>[];
  for (final u in script.codeUnits) {
    utf16
      ..add(u & 0xff)
      ..add(u >> 8);
  }
  return [
    '-NoProfile',
    '-NonInteractive',
    '-EncodedCommand',
    base64.encode(utf16),
  ];
}

/// Marco propio de la ventana en WSLg, en lugar de la cabecera gris de GTK: una
/// franja fina del color de la barra de la app, que arrastra la ventana (doble
/// clic maximiza) y lleva minimizar/maximizar/cerrar. Fuera de WSLg no pinta nada.
/// Va en `MaterialApp.builder`, por encima del `Navigator`: sin `Overlay`, así que
/// los botones no llevan tooltip.
class WslWindowFrame extends StatelessWidget {
  const WslWindowFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!WindowsFloat.frameless) return child;
    return ValueListenableBuilder<bool>(
      valueListenable: WindowsFloat.floating,
      // Misma forma con y sin franja: cambiarla rehace el Navigator y se pierde la pila.
      builder: (context, floating, child) => Column(
        children: [
          if (floating) const SizedBox.shrink() else const _WslCaption(),
          Expanded(child: child!),
        ],
      ),
      child: child,
    );
  }
}

class _WslCaption extends StatelessWidget {
  const _WslCaption();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg =
        (theme.appBarTheme.foregroundColor ?? theme.colorScheme.onSurface)
            .withValues(alpha: 0.7);
    Widget button(IconData icon, VoidCallback onPressed) => IconButton(
      icon: Icon(icon, size: 16, color: fg),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 40, height: 28),
      onPressed: onPressed,
    );
    return Material(
      color: theme.appBarTheme.backgroundColor ?? theme.colorScheme.surface,
      child: SizedBox(
        height: 28,
        child: Row(
          children: [
            const Expanded(child: DragToMoveArea(child: SizedBox.expand())),
            button(Icons.remove_rounded, () => windowManager.minimize()),
            button(Icons.crop_square_rounded, () async {
              if (await windowManager.isMaximized()) {
                await windowManager.unmaximize();
              } else {
                await windowManager.maximize();
              }
            }),
            button(Icons.close_rounded, () => windowManager.close()),
          ],
        ),
      ),
    );
  }
}
