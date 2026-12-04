import 'package:audioplayers/audioplayers.dart';

import 'clip_player.dart';

/// 用单个 [AudioPlayer] 实现的 [ClipPlayer]。
///
/// 循环播放时使用 [ReleaseMode.loop]，只播放一次时使用 [ReleaseMode.stop]。
class AudioplayersClipPlayer implements ClipPlayer {
  AudioplayersClipPlayer() : _player = AudioPlayer();

  final AudioPlayer _player;

  @override
  Future<void> playAsset(
    String assetPath, {
    required double volume,
    required bool loop,
    Duration? position,
  }) async {
    await _player.setReleaseMode(loop ? ReleaseMode.loop : ReleaseMode.stop);
    await _player.play(
      AssetSource(assetPath),
      volume: volume,
      position: position,
    );
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<Duration?> currentPosition() => _player.getCurrentPosition();

  @override
  Future<void> resume() => _player.resume();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}
