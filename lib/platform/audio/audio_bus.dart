import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app/app_settings.dart';
import 'audio_manifest.dart';
import 'clip_player.dart';
import 'flame_audio_clip_player.dart';

part 'audio_scope.dart';

/// 合集唯一的播放入口。每次进入游戏得到一个 [AudioScope]。
///
/// [open] 会使上一次访问失效并释放。设置变更时只把音量应用到当前访问。
/// 应用进入非活跃、隐藏或暂停时挂起背景音乐，回到前台后从挂起前的位置继续。
/// 游戏内暂停与这次系统挂起共用同一播放头，两边都结束后才恢复。
class AudioBus with WidgetsBindingObserver {
  /// 绑定 [settings]，并在其变化时刷新当前访问的音量。
  ///
  /// [createPlayer] 供测试注入 [ClipPlayer]。缺省时每个通道创建一个
  /// [FlameAudioClipPlayer]，由它直接封装 flame_audio。
  /// 构造后还需调用 [attach]，才会收到生命周期。
  AudioBus(this.settings, {ClipPlayer Function()? createPlayer})
    : _createPlayer = createPlayer ?? FlameAudioClipPlayer.new {
    settings.addListener(_onSettings);
  }

  /// 音量与静音的来源。本对象不复制这些值。
  final AppSettings settings;

  final ClipPlayer Function() _createPlayer;

  AudioScope? _active;
  var _token = 0;
  var _attached = false;
  var _disposed = false;

  /// 背景音乐的实际音量。
  ///
  /// 静音时为 0，否则是主音量与音乐音量的乘积，并限制在 0 到 1。
  double get musicVolume {
    if (settings.muted) {
      return 0;
    }
    return (settings.master * settings.music).clamp(0, 1).toDouble();
  }

  /// 音效的实际音量。
  ///
  /// 静音时为 0，否则是主音量与音效音量的乘积，并限制在 0 到 1。
  double get sfxVolume {
    if (settings.muted) {
      return 0;
    }
    return (settings.master * settings.sfx).clamp(0, 1).toDouble();
  }

  /// [scope] 是否仍是 [open] 之后尚未被替换或释放的那一次访问。
  bool isCurrent(AudioScope scope) => identical(_active, scope);

  /// 开始监听应用生命周期。重复调用或已经 [dispose] 时忽略。
  void attach() {
    if (_attached || _disposed) {
      return;
    }
    _attached = true;
    WidgetsBinding.instance.addObserver(this);
  }

  /// 开始一次游戏访问，并返回只属于这次访问的 [AudioScope]。
  ///
  /// 若已有进行中的访问，先释放它。随后才完成的播放请求会发现自己已失效，
  /// 并立刻停止，避免串到下一次访问。
  AudioScope open(AudioManifest manifest) {
    final previous = _active;
    final scope = AudioScope._(this, manifest, ++_token, _createPlayer);
    _active = scope;
    previous?.dispose();
    return scope;
  }

  /// [scope] 仍是当前访问时清空引用。由 [AudioScope.dispose] 调用。
  void detach(AudioScope scope) {
    if (identical(_active, scope)) {
      _active = null;
    }
  }

  /// 非活跃、隐藏或暂停时挂起当前音乐；回到前台后按暂停标记决定是否继续。
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final scope = _active;
    if (scope == null) {
      return;
    }
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      unawaited(scope.holdForSystem());
    } else if (state == AppLifecycleState.resumed) {
      unawaited(scope.releaseFromSystem());
    }
  }

  /// 解除设置监听和生命周期观察，并释放当前访问。可重复调用。
  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    settings.removeListener(_onSettings);
    if (_attached) {
      WidgetsBinding.instance.removeObserver(this);
    }
    _active?.dispose();
  }

  void _onSettings() {
    final scope = _active;
    if (scope == null) {
      return;
    }
    unawaited(scope.applyVolumes());
  }
}
