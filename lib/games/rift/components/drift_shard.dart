import 'dart:ui';

import 'package:flame/components.dart';

import '../../../theme/lumen_palette.dart';
import '../lumenrift_game.dart';

/// 流萤或裂隙。两者都沿 [velocity] 直线移动。
///
/// [harmful] 为真是裂隙，半径 [riftRadius]；否则是流萤，半径 [moteRadius]。
/// 飞出场地外 96 逻辑像素后从父节点移除。非进行中阶段停止位移，留在原地。
class DriftShard extends PositionComponent
    with HasGameReference<LumenriftGame> {
  DriftShard({
    required super.position,
    required this.velocity,
    required this.harmful,
  }) : super(
         anchor: Anchor.center,
         size: Vector2.all((harmful ? riftRadius : moteRadius) * 2),
         priority: 0,
       );

  /// 流萤半径，逻辑像素。
  static const moteRadius = 8.0;

  /// 裂隙半径，逻辑像素。
  static const riftRadius = 22.0;

  /// 每秒位移，逻辑像素。方向在生成时确定，之后不变。
  final Vector2 velocity;

  /// 为真时碰到光核会扣生命。
  final bool harmful;

  /// 碰撞半径，等于尺寸的一半。
  double get radius => size.x / 2;

  @override
  void update(double dt) {
    super.update(dt);
    if (game.phase != RunPhase.playing) {
      return;
    }

    position.add(velocity * dt);
    final field = game.size;
    // 留出 96 像素再移除，避免斜向飞出时过早消失。
    const margin = 96.0;
    final outside =
        position.x < -margin ||
        position.y < -margin ||
        position.x > field.x + margin ||
        position.y > field.y + margin;
    if (outside) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final center = Offset(radius, radius);
    if (harmful) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = LumenPalette.amberDeep
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      canvas.drawCircle(
        center,
        radius * 0.45,
        Paint()..color = LumenPalette.amberDeep.withValues(alpha: 0.45),
      );
      return;
    }

    canvas.drawCircle(center, radius * 1.8, Paint()..color = LumenPalette.halo);
    canvas.drawCircle(center, radius, Paint()..color = LumenPalette.amberSoft);
  }
}
