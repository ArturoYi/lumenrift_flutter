import 'package:flutter/widgets.dart';

import '../../kit/controls/touch_stick.dart';

/// 一次轮盘采样。旋钮留在盘内，方向是长度不超过 1 的向量。
class GulpAim {
  /// [knob] 是相对圆心的位移。[direction] 右和下为正。
  const GulpAim({required this.knob, required this.direction});

  /// 旋钮中心相对圆心的位置，长度不超过 [GulpStick.travel]。
  final Offset knob;

  /// 屏幕方向。分量在 -1 到 1，死区内为 [Offset.zero]。
  final Offset direction;
}

/// 「吞咽之城」的方向采样。画面由 [TouchStickView] 画。
///
/// 手指超出 [travel] 时，调用方用 [TouchStick.anchor] 把圆心挪到指尖内侧。
/// 偏移短于 [deadZone] 时洞不动。超过之后，方向长度随偏移增大，到盘沿时为 1。
/// 画面向下是地面纵深减小的方向。
abstract final class GulpStick {
  /// 轮盘外径。
  static double get diameter => TouchStick.diameter;

  /// 旋钮直径。
  static double get knobDiameter => TouchStick.knobDiameter;

  /// 死区，逻辑像素。短于这条时只移动旋钮，洞不动。
  static const deadZone = 16.0;

  /// 轮盘半径。
  static double get radius => TouchStick.radius;

  /// 旋钮中心能离开圆心的最远距离。
  static double get travel => TouchStick.travel;

  /// 把手指相对当前圆心的位移收成盘内旋钮和屏幕方向。
  static GulpAim aim(Offset delta) {
    if (!delta.dx.isFinite || !delta.dy.isFinite) {
      return const GulpAim(knob: Offset.zero, direction: Offset.zero);
    }
    final distance = delta.distance;
    final knob = distance > travel && distance > 0
        ? delta * (travel / distance)
        : delta;
    if (distance < deadZone || distance == 0) {
      return GulpAim(knob: knob, direction: Offset.zero);
    }
    final span = travel - deadZone;
    final magnitude = span <= 0
        ? 1.0
        : ((distance - deadZone) / span).clamp(0.0, 1.0);
    final direction = delta / distance * magnitude;
    return GulpAim(knob: knob, direction: direction);
  }

  /// 屏幕方向换成地面方向。手指往上拖，洞往大楼走。
  static Offset worldAim(Offset screen) {
    return Offset(screen.dx, -screen.dy);
  }

  /// 读屏用的方向。斜向时取更长的那一轴。
  static String label(Offset direction) {
    if (direction == Offset.zero) {
      return '中';
    }
    if (direction.dy.abs() >= direction.dx.abs()) {
      return direction.dy < 0 ? '上' : '下';
    }
    return direction.dx < 0 ? '左' : '右';
  }
}
