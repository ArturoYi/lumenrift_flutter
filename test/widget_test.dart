import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lumenrift_flutter/app/app_settings.dart';
import 'package:lumenrift_flutter/app/lumen_theme.dart';
import 'package:lumenrift_flutter/app/lumenrift_app.dart';
import 'package:lumenrift_flutter/games/game_module.dart';
import 'package:lumenrift_flutter/games/game_session.dart';
import 'package:lumenrift_flutter/games/rift/rift_module.dart';
import 'package:lumenrift_flutter/kit/controls/action_button.dart';
import 'package:lumenrift_flutter/kit/controls/virtual_stick.dart';
import 'package:lumenrift_flutter/platform/audio/audio_manifest.dart';
import 'package:lumenrift_flutter/shell/catalog_page.dart';
import 'package:lumenrift_flutter/games/rift/rift_theme.dart';
import 'package:lumenrift_flutter/theme/lumen_shell.dart';
import 'package:material_ui/material_ui.dart';

import 'app_harness.dart';

void main() {
  testWidgets('empty catalog follows the saved language', (tester) async {
    final dependencies = testDependencies(stored: const {'locale': 'zh'});
    await tester.pumpWidget(LumenriftApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    expect(find.text('还没有游戏'), findsOneWidget);

    await tester.tap(find.byTooltip('设置'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('No games yet'), findsOneWidget);
  });

  testWidgets('saved light theme overrides a dark platform', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final dependencies = testDependencies(
      stored: {'locale': 'zh', AppSettings.themeKey: 'light'},
      games: [_ProbeGame()],
    );
    await tester.pumpWidget(LumenriftApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    final context = tester.element(find.text('Probe'));
    final theme = Theme.of(context);
    expect(theme.brightness, Brightness.light);
    expect(theme.scaffoldBackgroundColor, LumenShell.light.surface);
    expect(
      tester.widget<Text>(find.text('Probe')).style?.color,
      LumenShell.light.onSurface,
    );
    expect(
      tester.widget<Text>(find.text('Probe summary')).style?.color,
      LumenShell.light.caption,
    );
    expect(
      tester
          .widgetList<Material>(find.byType(Material))
          .map((item) => item.color),
      contains(LumenColors.of(context).card),
    );
  });

  testWidgets('saved dark theme keeps the ink shell on a light platform', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final dependencies = testDependencies(
      stored: {'locale': 'zh', AppSettings.themeKey: 'dark'},
      games: [_ProbeGame()],
    );
    await tester.pumpWidget(LumenriftApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    final theme = Theme.of(tester.element(find.text('Probe')));
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, LumenShell.dark.surface);
    expect(
      tester.widget<Text>(find.text('Probe')).style?.color,
      LumenShell.dark.onSurface,
    );
    expect(
      tester.widget<Text>(find.text('Probe summary')).style?.color,
      LumenShell.dark.caption,
    );
  });

  testWidgets('settings switches appearance and can follow the platform', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final dependencies = testDependencies(stored: const {'locale': 'zh'});
    await tester.pumpWidget(LumenriftApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.text('还没有游戏'))).brightness,
      Brightness.light,
    );

    await tester.tap(find.byTooltip('设置'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('深色'));
    await tester.pumpAndSettle();

    expect(dependencies.settings.themeMode, 'dark');
    expect(
      Theme.of(tester.element(find.text('外观'))).scaffoldBackgroundColor,
      LumenShell.dark.surface,
    );

    await tester.tap(find.text('浅色'));
    await tester.pumpAndSettle();
    expect(dependencies.settings.themeMode, 'light');
    expect(
      Theme.of(tester.element(find.text('外观'))).brightness,
      Brightness.light,
    );

    await tester.tap(find.text('跟随系统').first);
    await tester.pumpAndSettle();
    expect(dependencies.settings.themeMode, isNull);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('外观'))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('a registered game opens after audio prepare', (tester) async {
    final dependencies = testDependencies(
      stored: const {'locale': 'zh'},
      games: [_ProbeGame()],
    );
    await tester.pumpWidget(LumenriftApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Probe'));
    await tester.pumpAndSettle();

    expect(find.text('probe'), findsOneWidget);
  });

  testWidgets('missing game stays on the shell message', (tester) async {
    final dependencies = testDependencies(stored: const {'locale': 'zh'});
    await tester.pumpWidget(LumenriftApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    GoRouter.of(tester.element(find.byType(CatalogPage))).go('/play/missing');
    await tester.pumpAndSettle();

    expect(find.text('没有找到这款游戏'), findsOneWidget);
  });

  testWidgets('virtual stick reports a direction and recenters', (
    tester,
  ) async {
    Offset? latest;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: VirtualStick(
            label: '移动',
            plate: const Color(0x14000000),
            stroke: const Color(0xFF000000),
            knob: const Color(0xFF000000),
            onChanged: (value) => latest = value,
          ),
        ),
      ),
    );

    final center = tester.getCenter(find.byType(VirtualStick));
    final gesture = await tester.startGesture(center);
    await gesture.moveBy(const Offset(40, 0));
    await tester.pump();

    expect(latest!.dx, greaterThan(0.5));
    expect(latest!.dy, 0);

    await gesture.up();
    await tester.pump();
    expect(latest, Offset.zero);
  });

  testWidgets('action button reports press edges', (tester) async {
    final events = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: ActionButton(
            label: '跳',
            fill: const Color(0xFF000000),
            foreground: const Color(0xFFFFFFFF),
            onPressStart: () => events.add('down'),
            onPressEnd: () => events.add('up'),
            onPressed: () => events.add('tap'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('跳'));
    await tester.pump();

    expect(events, ['down', 'up', 'tap']);
  });

  testWidgets('光隙 opens from the catalog and starts a run', (tester) async {
    final dependencies = testDependencies(
      stored: const {'locale': 'zh'},
      games: const [RiftModule()],
    );
    await tester.pumpWidget(LumenriftApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    expect(find.text('Lumenrift-Flutter'), findsOneWidget);
    await tester.tap(find.text('光隙'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('进入光隙'), findsOneWidget);
    await tester.tap(find.text('进入光隙'));
    await tester.pump();

    expect(find.text('进入光隙'), findsNothing);
    expect(find.text('流萤 0'), findsOneWidget);
    expect(
      tester
          .widget<Scaffold>(
            find.ancestor(
              of: find.text('流萤 0'),
              matching: find.byType(Scaffold),
            ),
          )
          .backgroundColor,
      RiftTheme.canvas,
    );
  });
}

class _ProbeGame implements GameModule {
  @override
  String get id => 'probe';

  @override
  String get title => 'Probe';

  @override
  String get summary => 'Probe summary';

  @override
  AudioManifest get audio => const AudioManifest();

  @override
  GameStage get stage => const GameStage(
    background: Color(0xFF000000),
    foreground: Color(0xFFFFFFFF),
  );

  @override
  Widget build(BuildContext context, GameSession session) {
    return Text(session.gameId);
  }
}
