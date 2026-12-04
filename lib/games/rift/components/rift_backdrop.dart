import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../theme/lumen_palette.dart';
import '../lumenrift_game.dart';

/// 背景上缓慢摆动的琥珀细线，不参与碰撞。
///
/// 共 7 条竖线，各自以不同相位左右偏移，周期大约 18 秒。
class RiftBackdrop extends Component with HasGameReference<LumenriftGame> {
  double _time = 0;
  final Paint _paint = Paint()
    ..color = LumenPalette.riftLine
    ..strokeWidth = 1;

  @override
  void update(double dt) {
    _time += dt;
  }

  @override
  void render(Canvas canvas) {
    final field = game.size;
    if (field.x <= 0 || field.y <= 0) {
      return;
    }

    for (var i = 0; i < 7; i++) {
      final sway = math.sin(_time * 0.35 + i) * 16;
      final x = (i + 0.5) * field.x / 7 + sway;
      canvas.drawLine(Offset(x, 0), Offset(x + 24, field.y), _paint);
    }
  }
}
