import 'package:lumenrift_flutter/platform/audio/clip_player.dart';

class RecordingClipPlayer implements ClipPlayer {
  RecordingClipPlayer() {
    created.add(this);
  }

  static final created = <RecordingClipPlayer>[];

  final events = <String>[];
  Duration position = Duration.zero;
  var playing = false;
  var disposed = false;

  @override
  Future<void> playAsset(
    String assetPath, {
    required double volume,
    required bool loop,
    Duration? position,
  }) async {
    events.add('play $assetPath');
    await Future<void>.delayed(Duration.zero);
    if (disposed) {
      return;
    }
    playing = true;
    this.position = position ?? Duration.zero;
    events.add('playing $assetPath');
  }

  @override
  Future<void> pause() async {
    playing = false;
    events.add('pause');
  }

  @override
  Future<Duration?> currentPosition() async => position;

  @override
  Future<void> resume() async {
    playing = true;
    events.add('resume');
  }

  @override
  Future<void> seek(Duration position) async {
    this.position = position;
    events.add('seek');
  }

  @override
  Future<void> setVolume(double volume) async {
    events.add('volume $volume');
  }

  @override
  Future<void> stop() async {
    playing = false;
    events.add('stop');
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    playing = false;
    events.add('dispose');
  }
}
