import 'package:flutter/widgets.dart';

import '../../kit/controls/touch_stick.dart';

/// 一次轮盘采样。旋钮留在盘内，方向只看横向。
class FallAim {
  /// [knob] 是相对圆心的位移。[direction] 为 -1、0 或 1。
  const FallAim({required this.knob, required this.direction});

  /// 旋钮中心相对圆心的位置，长度不超过 [FallStick.travel]。
  final Offset knob;

  /// 横向方向。负数为左，正数为右，0 表示还在死区内。
  final int direction;
}

/// 「下坠」的方向采样。画面由 [TouchStickView] 画。
///
/// 手指超出 [travel] 时，调用方用 [TouchStick.anchor] 把圆心挪到指尖内侧。
/// 横向偏移达到 [deadZone] 才推动小球，避免指尖抖动把球往两边甩。
abstract final class FallStick {
  /// 轮盘外径。
  static double get diameter => TouchStick.diameter;

  /// 旋钮直径。
  static double get knobDiameter => TouchStick.knobDiameter;

  /// 横向死区，逻辑像素。短于这条时只移动旋钮，小球不动。
  static const deadZone = 16.0;

  /// 轮盘半径。
  static double get radius => TouchStick.radius;

  /// 旋钮中心能离开圆心的最远距离。
  static double get travel => TouchStick.travel;

  /// 把手指相对当前圆心的位移收成盘内旋钮和横向方向。
  static FallAim aim(Offset delta) {
    if (!delta.dx.isFinite || !delta.dy.isFinite) {
      return const FallAim(knob: Offset.zero, direction: 0);
    }
    final distance = delta.distance;
    final knob = distance > travel && distance > 0
        ? delta * (travel / distance)
        : delta;
    if (delta.dx.abs() < deadZone) {
      return FallAim(knob: knob, direction: 0);
    }
    return FallAim(knob: knob, direction: delta.dx < 0 ? -1 : 1);
  }

  /// 读屏用的横向方向。
  static String label(int direction) {
    if (direction < 0) {
      return '左';
    }
    if (direction > 0) {
      return '右';
    }
    return '中';
  }
}
