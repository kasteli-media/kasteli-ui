import 'package:flutter/material.dart';

import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';

/// Barra compacta "ahora sonando" (estilo Spotify): visual + título/subtítulo a
/// la izquierda y controles play/pausa + stop a la derecha. Agnóstica de
/// negocio: radio, podcast, música… El estado lo gobierna quien la usa.
///
/// ```dart
/// AppNowPlayingBar(
///   leading: Image.network(logoUrl),
///   title: 'Radio 3',
///   subtitle: 'Nacional',
///   playing: isPlaying,
///   loading: isBuffering,
///   onPlayPause: controller.toggle,
///   onStop: controller.stop,
/// )
/// ```
class AppNowPlayingBar extends StatelessWidget {
  const AppNowPlayingBar({
    super.key,
    required this.title,
    required this.playing,
    required this.onPlayPause,
    required this.onStop,
    this.subtitle,
    this.leading,
    this.loading = false,
    this.action,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool playing;
  final bool loading;
  final VoidCallback onPlayPause;
  final VoidCallback onStop;

  /// Acción extra opcional a la izquierda de los controles (p. ej. un
  /// temporizador de apagado). Agnóstico de qué sea.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: AppRadius.brMd,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: ClipRRect(
                borderRadius: AppRadius.brSm,
                child: ExcludeSemantics(
                  child: leading ??
                      ColoredBox(
                        color: scheme.surfaceContainerHighest,
                        child: Icon(Icons.radio_rounded,
                            color: scheme.onSurfaceVariant),
                      ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                ],
              ),
            ),
            ?action,
            if (loading)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.sm),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else
              IconButton(
                icon: Icon(playing
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded),
                tooltip: playing ? 'Pausar' : 'Reproducir',
                onPressed: onPlayPause,
              ),
            IconButton(
              icon: const Icon(Icons.stop_rounded),
              tooltip: 'Detener',
              onPressed: onStop,
            ),
          ],
        ),
      ),
    );
  }
}
