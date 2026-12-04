import 'package:lumenrift_flutter/app/app_scope.dart';
import 'package:lumenrift_flutter/app/app_settings.dart';
import 'package:lumenrift_flutter/games/game_catalog.dart';
import 'package:lumenrift_flutter/games/game_module.dart';
import 'package:lumenrift_flutter/platform/audio/audio_bus.dart';
import 'package:lumenrift_flutter/platform/audio/clip_player.dart';
import 'package:lumenrift_flutter/platform/haptics/haptics.dart';
import 'package:lumenrift_flutter/platform/storage/key_value_store.dart';
import 'package:lumenrift_flutter/platform/storage/progress_store.dart';

import 'recording_clip_player.dart';

AppDependencies testDependencies({
  List<GameModule> games = const [],
  Map<String, Object?> stored = const {},
  ClipPlayer Function()? createPlayer,
}) {
  final store = MemoryStore(stored);
  final settings = AppSettings(store);
  return AppDependencies(
    settings: settings,
    audio: AudioBus(
      settings,
      createPlayer: createPlayer ?? RecordingClipPlayer.new,
    ),
    haptics: Haptics(settings),
    progress: ProgressStore(store),
    catalog: GameCatalog(games),
  );
}
