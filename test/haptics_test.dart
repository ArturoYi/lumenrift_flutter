import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumenrift_flutter/app/app_settings.dart';
import 'package:lumenrift_flutter/app/lumenrift_app.dart';
import 'package:lumenrift_flutter/platform/haptics/haptics.dart';
import 'package:lumenrift_flutter/platform/storage/key_value_store.dart';

import 'app_harness.dart';

void main() {
  test('haptics default on and the switch is stored', () async {
    final store = MemoryStore();
    final settings = AppSettings(store);

    expect(settings.hapticsEnabled, isTrue);
    await settings.setHapticsEnabled(false);

    expect(AppSettings(store).hapticsEnabled, isFalse);
  });

  test('turned off haptics do not reach the platform', () async {
    final settings = AppSettings(MemoryStore());
    await settings.setHapticsEnabled(false);
    final played = <HapticPulse>[];
    final haptics = Haptics(settings, play: (pulse) async {
      played.add(pulse);
    });

    haptics.light();
    haptics.medium();
    haptics.selection();
    await Future<void>.delayed(Duration.zero);

    expect(played, isEmpty);
  });

  test('a missing platform implementation is remembered', () async {
    var calls = 0;
    final haptics = Haptics(AppSettings(MemoryStore()), play: (_) async {
      calls++;
      throw MissingPluginException('HapticFeedback.vibrate');
    });

    haptics.light();
    await Future<void>.delayed(Duration.zero);
    haptics.medium();
    await Future<void>.delayed(Duration.zero);

    expect(calls, 1);
  });

  testWidgets('settings can turn vibration off', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final dependencies = testDependencies(stored: const {'locale': 'zh'});
    await tester.pumpWidget(LumenriftApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('设置'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('震动'));
    await tester.pumpAndSettle();

    expect(dependencies.settings.hapticsEnabled, isFalse);
  });
}
