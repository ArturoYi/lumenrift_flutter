import 'dart:async';

import 'package:flutter/services.dart';

import '../../app/app_settings.dart';

/// 一次触觉脉冲的强度。
enum HapticPulse {
  /// 轻触，用于连发的小事件。
  light,

  /// 中等冲击，用于碰撞或受击。
  medium,

  /// 选择变化，用于离散选项切换。
  selection,
}

/// 合集唯一的触觉入口。
///
/// 游戏调用 [light]、[medium] 或 [selection]。
/// 震动关闭时不触达系统。平台没有实现，或调用被系统拒绝时，
/// 记下这一次，之后的请求直接返回。
class Haptics {
  /// 绑定 [settings]。
  ///
  /// [play] 供测试替换系统调用。缺省时使用 [HapticFeedback] 的轻触、
  /// 中等冲击和选择点击，不使用整段系统振动。
  Haptics(this.settings, {Future<void> Function(HapticPulse pulse)? play})
    : _play = play ?? _platformPlay;

  /// 震动开关的来源。本对象不复制这个值。
  final AppSettings settings;

  final Future<void> Function(HapticPulse pulse) _play;

  var _unsupported = false;

  /// 发出一次轻触。
  void light() => _emit(HapticPulse.light);

  /// 发出一次中等冲击。
  void medium() => _emit(HapticPulse.medium);

  /// 发出一次选择点击。
  void selection() => _emit(HapticPulse.selection);

  void _emit(HapticPulse pulse) {
    if (!settings.hapticsEnabled || _unsupported) {
      return;
    }
    unawaited(_emitGuarded(pulse));
  }

  Future<void> _emitGuarded(HapticPulse pulse) async {
    try {
      await _play(pulse);
    } on MissingPluginException {
      _unsupported = true;
    } on PlatformException {
      _unsupported = true;
    }
  }

  static Future<void> _platformPlay(HapticPulse pulse) {
    switch (pulse) {
      case HapticPulse.light:
        return HapticFeedback.lightImpact();
      case HapticPulse.medium:
        return HapticFeedback.mediumImpact();
      case HapticPulse.selection:
        return HapticFeedback.selectionClick();
    }
  }
}
