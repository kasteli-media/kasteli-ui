import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  testWidgets('AppButton muestra el label y dispara onPressed', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: AppButton(
            label: 'Empezar',
            onPressed: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Empezar'), findsOneWidget);
    await tester.tap(find.byType(AppButton));
    expect(tapped, isTrue);
  });

  testWidgets('AppButton en loading deshabilita el tap', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: AppButton(
            label: 'Cargando',
            loading: true,
            onPressed: () => tapped = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(AppButton));
    expect(tapped, isFalse);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('AppSegmentedControl muestra opciones y notifica la elegida',
      (tester) async {
    String? picked;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: AppSegmentedControl<String>(
            values: const ['Libre', 'Distancia', 'Tiempo'],
            selected: 'Libre',
            labelBuilder: (v) => v,
            onChanged: (v) => picked = v,
          ),
        ),
      ),
    );

    expect(find.text('Distancia'), findsOneWidget);
    await tester.tap(find.text('Distancia'));
    expect(picked, 'Distancia');
  });

  testWidgets('AppStatTile pinta valor y label en mayúsculas', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(
          body: AppStatTile(value: '5,20 km', label: 'Distancia'),
        ),
      ),
    );

    expect(find.text('5,20 km'), findsOneWidget);
    expect(find.text('DISTANCIA'), findsOneWidget);
  });

  testWidgets('AppStatTile expone un único nodo semántico legible',
      (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(
          body: AppStatTile(value: '5,20 km', label: 'Distancia'),
        ),
      ),
    );

    expect(find.bySemanticsLabel('Distancia: 5,20 km'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('AppEmptyState muestra título, mensaje y dispara la acción',
      (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: AppEmptyState(
            icon: Icons.directions_run_rounded,
            title: 'Sin carreras',
            message: 'Sal a correr.',
            action: AppButton(label: 'Empezar', onPressed: () => tapped = true),
          ),
        ),
      ),
    );

    expect(find.text('Sin carreras'), findsOneWidget);
    expect(find.text('Sal a correr.'), findsOneWidget);
    await tester.tap(find.byType(AppButton));
    expect(tapped, isTrue);
  });

  testWidgets('AppProgressBar pinta etiquetas y la barra', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(
          body: AppProgressBar(value: 0.4, label: 'Objetivo', trailing: '2 / 5'),
        ),
      ),
    );

    expect(find.text('Objetivo'), findsOneWidget);
    expect(find.text('2 / 5'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('AppListTile muestra textos y dispara onTap', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: AppListTile(
            title: 'Rodaje suave',
            subtitle: '20 min',
            leading: const Icon(Icons.directions_run_rounded),
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Rodaje suave'), findsOneWidget);
    expect(find.text('20 min'), findsOneWidget);
    await tester.tap(find.byType(AppListTile));
    expect(tapped, isTrue);
  });

  testWidgets('AppSwitchTile alterna al tocar la fila', (tester) async {
    var value = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => AppSwitchTile(
              title: 'Recordatorio diario',
              value: value,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Recordatorio diario'), findsOneWidget);
    await tester.tap(find.text('Recordatorio diario'));
    await tester.pump();
    expect(value, isTrue);
  });

  testWidgets('AppNowPlayingBar: play/pause y stop disparan callbacks',
      (tester) async {
    var toggled = false;
    var stopped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: AppNowPlayingBar(
            title: 'Radio 3',
            subtitle: 'Nacional',
            playing: true,
            onPlayPause: () => toggled = true,
            onStop: () => stopped = true,
          ),
        ),
      ),
    );

    expect(find.text('Radio 3'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.pause_rounded));
    expect(toggled, isTrue);
    await tester.tap(find.byIcon(Icons.stop_rounded));
    expect(stopped, isTrue);
  });

  testWidgets('AppBarChart pinta una barra por entrada con su etiqueta',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(
          body: AppBarChart(bars: [
            AppBarChartBar(label: 'S1', value: 10),
            AppBarChartBar(label: 'S2', value: 20, highlight: true),
          ]),
        ),
      ),
    );

    expect(find.text('S1'), findsOneWidget);
    expect(find.text('S2'), findsOneWidget);
  });

  testWidgets('AppBadge muestra label e icono', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(
          body: AppBadge(
            label: 'Alcanzado',
            tone: AppBadgeTone.success,
            icon: Icons.check_rounded,
          ),
        ),
      ),
    );

    expect(find.text('Alcanzado'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
  });

  testWidgets('AppMediaCard muestra textos y dispara onTap', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: AppMediaCard(
            title: '5,20 km',
            subtitle: 'Hoy · 28:14',
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('5,20 km'), findsOneWidget);
    expect(find.text('Hoy · 28:14'), findsOneWidget);
    await tester.tap(find.byType(AppMediaCard));
    expect(tapped, isTrue);
  });
  /// El anillo de foco es lo ÚNICO que dice dónde está parado el mando en una
  /// tele: si la tarjeta enfocada no se pinta distinta, la app es inusable.
  testWidgets('AppMediaCard con el foco puesto pinta el anillo de marca', (tester) async {
    final theme = AppTheme.dark();
    Future<void> pump({required bool autofocus}) => tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: AppMediaCard(title: 'Canal 1', onTap: () {}, autofocus: autofocus),
            ),
          ),
        );

    BorderSide sideOf() {
      final card = tester.widget<Card>(find.byType(Card));
      final shape = card.shape as RoundedRectangleBorder?;
      return shape?.side ?? BorderSide.none;
    }

    await pump(autofocus: false);
    await tester.pumpAndSettle();
    expect(sideOf().width, 0, reason: 'sin foco hereda la forma del tema');

    await pump(autofocus: true);
    await tester.pumpAndSettle();
    expect(sideOf().color, theme.colorScheme.primary);
    expect(sideOf().width, focusRingWidth);
  });

  /// En la tele el mando solo tiene OK: si la estrella de favoritos puede
  /// recibir foco, bajar por la lista acaba en ella y OK marca un favorito en
  /// vez de abrir el canal (pasó en la tele el 21-ago-2026).
  testWidgets('TvSkipFocus deja el botón secundario fuera del foco en televisor',
      (tester) async {
    Future<void> pump() => tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Row(
                children: [
                  TvSkipFocus(
                    child: IconButton(
                      icon: const Icon(Icons.star_border_rounded),
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

    bool starCanFocus() => tester
        .widget<ExcludeFocus>(find.byType(ExcludeFocus))
        .excluding;

    TvMode.debugSetIsTv(false);
    await pump();
    expect(starCanFocus(), isFalse, reason: 'en móvil el botón es normal');

    TvMode.debugSetIsTv(true);
    await pump();
    expect(starCanFocus(), isTrue);
    TvMode.debugSetIsTv(false);
  });

  /// La contrapartida: si la estrella no se puede enfocar, el mando necesita
  /// una tecla para el favorito. En lista es la derecha (no lleva a ningún
  /// sitio); en rejilla la derecha es navegación y NO puede robarse.
  testWidgets('TvSecondaryAction ata la acción a la derecha solo en listas',
      (tester) async {
    var fired = 0;
    Future<void> pump({required bool horizontalNeighbours}) =>
        tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: TvSecondaryAction(
                onAction: () => fired++,
                horizontalNeighbours: horizontalNeighbours,
                child: TextButton(
                  autofocus: true,
                  onPressed: () {},
                  child: const Text('Canal 1'),
                ),
              ),
            ),
          ),
        );

    TvMode.debugSetIsTv(true);
    await pump(horizontalNeighbours: false);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(fired, 1, reason: 'en una lista vertical la derecha marca favorito');

    fired = 0;
    await pump(horizontalNeighbours: true);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(fired, 0, reason: 'en rejilla la derecha navega');

    await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    expect(fired, 1, reason: 'la tecla MENÚ vale en cualquier vista');
    TvMode.debugSetIsTv(false);
  });

  test('tvAutofocus solo enfoca el primer elemento y solo en televisor', () {
    TvMode.debugSetIsTv(false);
    expect(tvAutofocus(0), isFalse, reason: 'en móvil no se pone foco solo');

    TvMode.debugSetIsTv(true);
    expect(tvAutofocus(0), isTrue);
    expect(tvAutofocus(1), isFalse, reason: 'solo el primero abre el baile');
    TvMode.debugSetIsTv(false);
  });
}
