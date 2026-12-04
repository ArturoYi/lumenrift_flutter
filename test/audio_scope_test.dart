import 'package:flutter_test/flutter_test.dart';
import 'package:lumenrift_flutter/app/app_settings.dart';
import 'package:lumenrift_flutter/platform/audio/audio_bus.dart';
import 'package:lumenrift_flutter/platform/audio/audio_manifest.dart';
import 'package:lumenrift_flutter/platform/storage/key_value_store.dart';

import 'recording_clip_player.dart';

void main() {
  setUp(RecordingClipPlayer.created.clear);

  AudioBus bus() {
    return AudioBus(
      AppSettings(MemoryStore()),
      createPlayer: RecordingClipPlayer.new,
    );
  }

  const manifest = AudioManifest(bgm: {'theme': 'games/a/theme.mp3'});

  test('mute silences music without opening a player', () async {
    final settings = AppSettings(MemoryStore());
    final audio = AudioBus(settings, createPlayer: RecordingClipPlayer.new);

    expect(audio.musicVolume, 1);
    await settings.setMuted(true);

    expect(audio.musicVolume, 0);
    expect(RecordingClipPlayer.created, isEmpty);
  });

  test('a scope that exits drops a late background start', () async {
    final audio = bus();
    final scope = audio.open(manifest);
    final pending = scope.playBgm('theme');
    scope.dispose();
    await pending;

    final player = RecordingClipPlayer.created.single;
    expect(player.playing, isFalse);
    expect(player.events, contains('stop'));
  });

  test('opening another game retires the previous scope', () async {
    final audio = bus();
    final first = audio.open(manifest);
    await first.playBgm('theme');
    final player = RecordingClipPlayer.created.single;

    final second = audio.open(const AudioManifest());

    expect(first.active, isFalse);
    expect(second.active, isTrue);
    expect(player.events, contains('stop'));
  });

  test('game pause and system pause share one playhead', () async {
    final audio = bus();
    final scope = audio.open(manifest);
    await scope.playBgm('theme');
    final player = RecordingClipPlayer.created.single;
    player.position = const Duration(seconds: 4);

    await scope.holdForSystem();
    await scope.pause();
    await scope.releaseFromSystem();

    expect(player.events.where((event) => event == 'resume'), isEmpty);

    await scope.resume();

    expect(player.events, contains('resume'));
    expect(player.playing, isTrue);
  });
}
