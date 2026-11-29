# ui_kit — Design System

Sistema de diseño **reutilizable y agnóstico de negocio**. Es la capa visual
compartida de la que cuelgan todas las apps del monorepo (hoy Stride; mañana,
las que vengan). Una app **nunca** usa `FilledButton`/`ChoiceChip`/colores
crudos directamente: usa los componentes y tokens de aquí, de modo que el
look&feel vive en **un único sitio** y evoluciona de golpe para todas.

> **Regla de oro:** en `ui_kit` no entra lógica de negocio. Nada de "carrera",
> "ritmo" ni "FC". Solo piezas de presentación genéricas (un botón, una
> métrica, un estado vacío). Lo específico de cada app vive en `apps/<app>`.
> Si dudas de si algo va aquí, pregúntate: *¿lo reusaría una app totalmente
> distinta?* Si no, no va en ui_kit.

---

## Por qué esto (la doctrina)

El objetivo es poder tener **N apps** con coherencia visual y coste marginal
bajo. Eso se consigue separando tres capas:

| Capa | Paquete | Qué contiene | Cambia con… |
|---|---|---|---|
| **Tokens** | `ui_kit/tokens` | Constantes de diseño: espaciado, radios, paleta semántica | el rediseño global |
| **Tema** | `ui_kit/theme` | Cómo se aplican los tokens a Material (`ThemeData`) | la marca (color seed) |
| **Componentes** | `ui_kit/components` | Widgets compuestos y consistentes | la necesidad de UI |

La app solo **compone** componentes y lee el tema. No define estilos sueltos.

---

## Estructura

```
lib/
├── ui_kit.dart                 # único punto de import público
└── src/
    ├── tokens/
    │   ├── app_spacing.dart     # escala de espaciado (múltiplos de 4)
    │   ├── app_radius.dart      # radios de borde estándar
    │   └── app_palette.dart     # colores semánticos (ThemeExtension)
    ├── theme/
    │   └── app_theme.dart       # AppTheme.light() / AppTheme.dark()
    └── components/
        ├── app_button.dart          # botón (primary/secondary/text, loading)
        ├── app_card.dart            # tarjeta contenedora
        ├── app_badge.dart           # pastilla de estado (tonos semánticos)
        ├── app_bar_chart.dart       # gráfico de barras simple (sin deps)
        ├── app_segmented_control.dart  # selector de 1-entre-N (genérico <T>)
        ├── app_stat_tile.dart       # métrica destacada (valor + label)
        ├── app_section_header.dart  # cabecera de sección (+ acción)
        ├── app_empty_state.dart     # estado vacío (icono + texto + acción)
        ├── app_progress_bar.dart    # barra de progreso (+ etiquetas)
        ├── app_list_tile.dart       # fila de lista plana (dentro de cards)
        ├── app_switch_tile.dart     # fila con interruptor (ajustes)
        ├── app_media_card.dart      # fila con miniatura, elevada (navegable)
        └── app_now_playing_bar.dart # mini-barra "ahora sonando" (play/stop)
```

Importa siempre el barrel: `import 'package:ui_kit/ui_kit.dart';`

---

## Uso

```dart
MaterialApp(
  theme: AppTheme.light(),
  darkTheme: AppTheme.dark(),
  themeMode: ThemeMode.dark,
  home: ...,
)
```

```dart
// Espaciado y radios: nunca números mágicos.
Padding(padding: EdgeInsets.all(AppSpacing.md), child: ...)

// Colores semánticos que no cubre el ColorScheme:
Container(color: context.palette.success)

// Componentes:
AppButton(label: 'Empezar', icon: Icons.play_arrow_rounded, onPressed: ...)
AppStatTile(value: '5,20 km', label: 'Distancia')
AppSegmentedControl<Media>(values: ..., selected: ..., labelBuilder: ..., onChanged: ...)
AppEmptyState(icon: ..., title: ..., message: ..., action: AppButton(...))
AppMediaCard(leading: ..., title: ..., subtitle: ..., trailing: ..., onTap: ...)
```

Cada componente tiene dartdoc con ejemplo en su fichero.

---

## Catálogo visual (Widgetbook)

Los componentes se ven aislados, con sus variantes y switch light/dark, en el
catálogo (estilo Storybook):

```bash
cd apps/catalog && flutter run
```

**Norma:** todo componente nuevo de `ui_kit` añade su(s) caso(s) de uso al
catálogo en el mismo cambio. Es la documentación viva del sistema.

---

## Cambiar la marca (rebrand) — un solo punto

Toda la identidad sale de **un color semilla**. Para rebrandar:

1. En `src/theme/app_theme.dart`, cambia `AppTheme.seed`.
2. (Modo oscuro) ajusta las superficies en capas `_bg`/`_surface1`/`_surface2`
   si la marca no es dark-tipo-Netflix.
3. Si la nueva marca necesita otros colores de estado, ajusta `AppPalette`.

Nada más. Botones, chips, foco de inputs, acentos… todo se reseed-ea solo,
porque los componentes leen del tema, no de constantes propias.

> El tema **blinda** los colores que Material deriva del seed
> (`secondary`/`tertiary`/`secondaryContainer`) anclándolos a la marca, para que
> no se cuelen tonos turbios fuera de paleta. Si añades un componente que use
> esos roles, ya saldrá on-brand.

---

## Cómo arrancar una app nueva reusando este sistema

Para sumar un `apps/<nueva_app>` al monorepo y reutilizar el design system:

1. **Crea el paquete** dentro de `apps/` y añádelo al `workspace:` de la raíz
   (pub workspace nativo → un solo lockfile).
2. **Depende de `ui_kit`** (y de `core` si necesitas utilidades sin UI) con
   `path:` en su `pubspec.yaml`.
3. En el `MaterialApp`, usa `AppTheme.light()/dark()`. Si la app es de otra
   marca, **no dupliques el tema**: parametriza `seed` (ver rebrand) o, si
   conviven varias marcas, extrae `AppTheme` a una fábrica que reciba el seed.
4. **Compón** pantallas con los componentes de `ui_kit`. Lo específico de esa
   app (sus modelos, controladores, features) vive en `apps/<nueva_app>/lib/
   features/<feature>/`, nunca en `ui_kit`.
5. Añade los componentes nuevos **genéricos** que surjan a `ui_kit` (+ catálogo
   + test); los no genéricos se quedan en la app.

Así, 1 o 15 apps comparten la misma base visual y el mismo coste de mantenimiento.

---

## Verificación

```bash
flutter analyze            # limpio
flutter test               # por paquete; los componentes tienen widget tests
```
