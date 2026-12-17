import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app_scope.dart';
import 'app/app_settings.dart';
import 'app/lumenrift_app.dart';
import 'games/game_catalog.dart';
import 'platform/audio/audio_bus.dart';
import 'platform/haptics/haptics.dart';
import 'platform/storage/key_value_store.dart';
import 'platform/storage/launch_store.dart';
import 'platform/storage/progress_store.dart';

/// 读出本地偏好，接上设置、音频总线和触觉入口，再启动 [LumenriftApp]。
///
/// [SharedPreferences] 必须在 [runApp] 之前完成初始化，
/// 否则首帧拿不到已保存的语言、音量和是否首次启动。
/// [AudioBus.attach] 也在首帧前调用，使生命周期回调从启动起就生效。
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final store = PreferencesStore(preferences);
  final settings = AppSettings(store);
  final audio = AudioBus(settings)..attach();
  runApp(
    LumenriftApp(
      dependencies: AppDependencies(
        settings: settings,
        audio: audio,
        haptics: Haptics(settings),
        progress: ProgressStore(store),
        launch: LaunchStore(store),
        catalog: gameCatalog,
      ),
    ),
  );
}
