import 'dart:async';

import 'package:flutter/material.dart';

/// Botón de temporizador de apagado reutilizable. Gestiona su propio [Timer] y,
/// al expirar, llama [onElapsed] (p. ej. parar la radio o pausar el vídeo).
/// Opciones: 15/30/45/60 min, y cancelar si hay uno activo. Agnóstico de negocio.
class SleepTimerButton extends StatefulWidget {
  const SleepTimerButton({super.key, required this.onElapsed, this.color});

  /// Se llama cuando vence el temporizador.
  final VoidCallback onElapsed;

  /// Color del icono (para barras oscuras del reproductor, etc.).
  final Color? color;

  @override
  State<SleepTimerButton> createState() => _SleepTimerButtonState();
}

class _SleepTimerButtonState extends State<SleepTimerButton> {
  Timer? _timer;
  bool _active = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _set(int minutes) {
    _timer?.cancel();
    if (minutes <= 0) {
      setState(() => _active = false);
      _toast('Temporizador cancelado');
      return;
    }
    setState(() => _active = true);
    _timer = Timer(Duration(minutes: minutes), () {
      widget.onElapsed();
      if (mounted) setState(() => _active = false);
    });
    _toast('Se apagará en $minutes min');
  }

  void _toast(String msg) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg),
        duration: const Duration(milliseconds: 1200),
      ));
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      tooltip: 'Temporizador de apagado',
      icon: Icon(
        _active ? Icons.bedtime_rounded : Icons.bedtime_outlined,
        color: widget.color,
      ),
      onSelected: _set,
      itemBuilder: (_) => [
        if (_active)
          const PopupMenuItem(value: 0, child: Text('Cancelar temporizador')),
        const PopupMenuItem(value: 15, child: Text('15 minutos')),
        const PopupMenuItem(value: 30, child: Text('30 minutos')),
        const PopupMenuItem(value: 45, child: Text('45 minutos')),
        const PopupMenuItem(value: 60, child: Text('1 hora')),
      ],
    );
  }
}
