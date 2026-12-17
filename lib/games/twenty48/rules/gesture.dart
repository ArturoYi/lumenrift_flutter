import 'dart:math' as math;

import 'match.dart';

/// 滑动超过这个距离才算一次方向输入。
const swipeSlop = 30.0;

/// 主轴位移必须大于副轴的这个倍数，斜着滑不算。
const swipeDominance = 1.5;

/// 棋盘被顶住时沿该方向挪动的距离。
const shakeDistance = 6.0;

/// 根据一次拖动的位移判断方向。
///
/// 主轴不足 [swipeSlop]，或没有超过副轴的 [swipeDominance] 倍时，返回 `null`。
Direction? directionOfSwipe(double dx, double dy) {
  final absX = dx.abs();
  final absY = dy.abs();
  if (absX < swipeSlop && absY < swipeSlop) {
    return null;
  }
  if (absX > absY * swipeDominance) {
    return dx > 0 ? Direction.right : Direction.left;
  }
  if (absY > absX * swipeDominance) {
    return dy > 0 ? Direction.down : Direction.up;
  }
  return null;
}

/// 无效移动的抖动位移。
///
/// [t] 从 0 到 1。起点和终点都是 0，中途沿 [direction] 探出 [shakeDistance]。
/// [horizontal] 为真时只返回横向分量。
double shakeOffset(Direction direction, double t, {bool horizontal = true}) {
  if (t <= 0 || t >= 1) {
    return 0;
  }
  final distance = math.sin(t.clamp(0, 1) * math.pi) * shakeDistance;
  final sign = switch (direction) {
    Direction.left || Direction.up => -1.0,
    Direction.right || Direction.down => 1.0,
  };
  final along = sign * distance;
  final vertical = switch (direction) {
    Direction.up || Direction.down => true,
    Direction.left || Direction.right => false,
  };
  if (horizontal) {
    return vertical ? 0 : along;
  }
  return vertical ? along : 0;
}
