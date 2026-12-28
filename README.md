# kasteli-ui

Lo común de las apps de **Kasteli Media** (XStream, XRadio y las que vengan):

| Paquete | Qué es |
|---|---|
| [`packages/ui_kit`](packages/ui_kit) | Kit de diseño: `AppTheme` (oscuro, rojo `#E50914`), tokens (`AppSpacing`, `AppRadius`, `AppPalette`) y componentes (`AppMediaCard`, `AppNowPlayingBar`, `SleepTimerButton`, modo tele…). Sin lógica de negocio. |
| [`packages/desktop_window`](packages/desktop_window) | Ventana flotante siempre encima y marco propio en Windows / WSLg. |
| [`packages/webos_remote`](packages/webos_remote) | Mando de teles LG (webOS) por la red de casa: buscar, emparejar, encender, abrir apps con su contenido, volumen, pausa y teclas. Dart puro. |

## Usarlo desde una app

```yaml
dependencies:
  ui_kit:
    git:
      url: https://github.com/kasteli-media/kasteli-ui.git
      path: packages/ui_kit
      ref: v1.0.0
  desktop_window:
    git:
      url: https://github.com/kasteli-media/kasteli-ui.git
      path: packages/desktop_window
      ref: v1.0.0
```

Las apps apuntan a un **tag** (`v1.0.0`, `v1.1.0`…), no a `main`: un cambio aquí no
llega a una app hasta que esta sube de tag. Así cada app decide cuándo coger el
estilo nuevo y una compilación nunca cambia por sorpresa.

**El repo es público** a propósito: solo lleva piezas comunes, sin datos ni claves de nadie, y así las
compilaciones de las apps (GitHub Actions) lo descargan sin tokens.

## Cambiar algo

1. Cambio en `packages/…`, `flutter analyze` + `flutter test` (lo corre la CI).
2. Tag nuevo: `vX.Y.Z` (minor para añadir, major si rompe algo).
3. En cada app que lo quiera, subir el `ref:` y comprobar.

Origen: sacado de `kasteli-media/xstream-flutter` (`packages/ui_kit` y
`packages/desktop_window`, commit `50c277f`).
