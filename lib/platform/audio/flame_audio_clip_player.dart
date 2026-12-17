import 'package:flame_audio/bgm.dart';
import 'package:flame_audio/flame_audio.dart';

import 'clip_player.dart';

/// 一条直接封装 flame_audio 的通道。
///
/// 背景音乐用单独的 [Bgm]，音效用 [FlameAudio.play]。
/// 不使用 [FlameAudio.bgm]，也不调用 [Bgm.initialize]。那个单例会自己监听
/// 应用生命周期，和 AudioBus 的暂停叠在一起。
///
/// flame_audio 默认从 `assets/audio/` 读取。清单路径相对于 `assets/`，
/// 所以这里把 [FlameAudio.audioCache] 的前缀改成 `assets/`。
class FlameAudioClipPlayer implements ClipPlayer {
  /// 校正共享缓存的前缀。音效播放和背景音乐都使用这份缓存。
  FlameAudioClipPlayer() {
    final cache = FlameAudio.audioCache;
    if (cache.prefix != _prefix) {
      cache.prefix = _prefix;
    }
  }

  static const _prefix = 'assets/';

  Bgm? _music;
  AudioPlayer? _effect;
  var _musicActive = false;

  Bgm _ensureMusic() {
    return _music ??= FlameAudio.bgmFactory(audioCache: FlameAudio.audioCache);
  }

  @override
  Future<void> playAsset(
    String assetPath, {
    required double volume,
    required bool loop,
    Duration? position,
  }) async {
    if (loop) {
      await _disposeEffect();
      final music = _ensureMusic();
      await music.play(assetPath, volume: volume);
      _musicActive = true;
      if (position != null) {
        await music.audioPlayer.seek(position);
      }
      return;
    }

    if (_musicActive) {
      await _music?.stop();
      _musicActive = false;
    }
    await _disposeEffect();
    final effect = await FlameAudio.play(assetPath, volume: volume);
    _effect = effect;
    if (position != null) {
      await effect.seek(position);
    }
  }

  @override
  Future<void> pause() {
    if (_musicActive) {
      return _ensureMusic().pause();
    }
    return _effect?.pause() ?? Future<void>.value();
  }

  @override
  Future<Duration?> currentPosition() {
    if (_musicActive) {
      return _ensureMusic().audioPlayer.getCurrentPosition();
    }
    return _effect?.getCurrentPosition() ?? Future<Duration?>.value();
  }

  @override
  Future<void> resume() {
    if (_musicActive) {
      return _ensureMusic().resume();
    }
    return _effect?.resume() ?? Future<void>.value();
  }

  @override
  Future<void> seek(Duration position) {
    if (_musicActive) {
      return _ensureMusic().audioPlayer.seek(position);
    }
    return _effect?.seek(position) ?? Future<void>.value();
  }

  @override
  Future<void> setVolume(double volume) {
    if (_musicActive) {
      return _ensureMusic().audioPlayer.setVolume(volume);
    }
    return _effect?.setVolume(volume) ?? Future<void>.value();
  }

  @override
  Future<void> stop() async {
    if (_music != null) {
      await _music!.stop();
    }
    await _effect?.stop();
  }

  @override
  Future<void> dispose() async {
    final music = _music;
    final effect = _effect;
    _music = null;
    _effect = null;
    _musicActive = false;
    if (music != null) {
      await music.dispose();
    }
    if (effect != null) {
      await effect.dispose();
    }
  }

  Future<void> _disposeEffect() async {
    final effect = _effect;
    _effect = null;
    if (effect != null) {
      await effect.dispose();
    }
  }
}
