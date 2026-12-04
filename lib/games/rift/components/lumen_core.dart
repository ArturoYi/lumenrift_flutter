import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../theme/lumen_palette.dart';
import '../lumenrift_game.dart';

/// 玩家操纵的光核。
///
/// 键盘向量优先于指针。有键盘输入时取消指针跟踪，
/// 并以每秒 320 逻辑像素移动。仅有指针时按指数平滑追向 [aim]，
/// 时间常数约 1/12 秒，帧率变化时手感保持稳定。
/// 受伤后在 [invulnerableFor] 秒内闪烁，此间免疫裂隙。
class LumenCore extends PositionComponent with HasGameReference<LumenriftGame> {
  LumenCore()
    : super(anchor: Anchor.center, size: Vector2.all(radius * 2), priority: 10);

  /// 碰撞和绘制半径，逻辑像素。
  static const radius = 18.0;

  /// 键盘移动速度，逻辑像素/秒。
  static const _speed = 320.0;

  /// 指针瞄准点，坐标系与游戏画面一致，原点在左上角。
  final Vector2 aim = Vector2.zero();

  /// 键盘方向。各分量通常为 -1、0 或 1，斜向在使用前会归一化。
  ///
  /// 长度大于 0 时优先于 [aim]。
  final Vector2 keyboard = Vector2.zero();

  /// 为真时每帧向 [aim] 平滑移动。键盘输入会把它清掉。
  bool trackingPointer = false;

  /// 剩余无敌时间，秒。0 表示可以被裂隙击中。
  double invulnerableFor = 0;

  /// [invulnerableFor] 尚未耗尽。
  bool get invulnerable => invulnerableFor > 0;

  /// 进入 0.9 秒无敌。重复调用会把剩余时间重新设为 0.9 秒。
  void stun() {
    invulnerableFor = 0.9;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (invulnerableFor > 0) {
      invulnerableFor = math.max(0, invulnerableFor - dt);
    }
    if (game.phase != RunPhase.playing) {
      return;
    }

    if (keyboard.length2 > 0) {
      trackingPointer = false;
      position.add(keyboard.normalized() * _speed * dt);
    } else if (trackingPointer) {
      position.lerp(aim, 1 - math.exp(-12 * dt));
    }
    _stayInside();
  }

  /// 把光核限制在场地内，边缘留出自身半径。场地比光核还小时不夹紧。
  void _stayInside() {
    final field = game.size;
    if (field.x <= radius * 2 || field.y <= radius * 2) {
      return;
    }
    position.x = position.x.clamp(radius, field.x - radius).toDouble();
    position.y = position.y.clamp(radius, field.y - radius).toDouble();
  }

  @override
  void render(Canvas canvas) {
    final center = Offset(radius, radius);
    // 无敌时大约每秒闪 7 下，在主色和浅色之间交替。
    final blinking = invulnerable && (invulnerableFor * 14).floor().isEven;
    canvas.drawCircle(
      center,
      radius * 1.85,
      Paint()
        ..color = LumenPalette.halo
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = blinking ? LumenPalette.amberSoft : LumenPalette.amber,
    );
  }
}
