import 'package:material_ui/material_ui.dart';

import '../games/game_mark.dart';

/// 一款游戏的单色标志。
///
/// 线稿只用主题主色。浅色里是深紫，深色里是天蓝。
class GameLogo extends StatelessWidget {
  /// [mark] 决定画哪一款游戏的图形。
  /// [dimension] 是边长，默认 [extent]。
  const GameLogo({super.key, required this.mark, this.dimension = extent});

  /// 目录格子里的边长。
  static const extent = 72.0;

  /// 要画的图形。
  final GameMark mark;

  /// 画出的边长。线稿按这个尺寸相对 [extent] 缩放。
  final double dimension;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: dimension,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.32)),
          ),
          child: CustomPaint(
            painter: _LogoPainter(mark: mark, color: color),
          ),
        ),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter({required this.mark, required this.color});

  final GameMark mark;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / GameLogo.extent;
    canvas.save();
    canvas.scale(scale);
    switch (mark) {
      case GameMark.rift:
        _rift(canvas, color);
      case GameMark.fall:
        _fall(canvas, color);
      case GameMark.rally:
        _rally(canvas, color);
      case GameMark.tiles:
        _tiles(canvas, color);
      case GameMark.gulp:
        _gulp(canvas, color);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LogoPainter oldDelegate) {
    return oldDelegate.mark != mark || oldDelegate.color != color;
  }
}

Paint _stroke(Color color) {
  return Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
}

Paint _fill(Color color) => Paint()..color = color;

/// 裂隙折线，上方一点流萤。
void _rift(Canvas canvas, Color color) {
  canvas.drawCircle(const Offset(36, 16), 3.5, _fill(color));
  final crack = Path()
    ..moveTo(36, 26)
    ..lineTo(29, 38)
    ..lineTo(43, 44)
    ..lineTo(29, 52)
    ..lineTo(36, 60);
  canvas.drawPath(crack, _stroke(color));
}

/// 球在缺口上方，地板分成两截，下面是追上的线。
void _fall(Canvas canvas, Color color) {
  final fill = _fill(color);
  canvas.drawCircle(const Offset(36, 24), 5, fill);
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(14, 38, 16, 8),
      const Radius.circular(2),
    ),
    fill,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(42, 38, 16, 8),
      const Radius.circular(2),
    ),
    fill,
  );
  canvas.drawLine(const Offset(20, 56), const Offset(52, 56), _stroke(color));
}

/// 近宽远窄的球场，中线是网，上半场一颗球。
void _rally(Canvas canvas, Color color) {
  final stroke = _stroke(color);
  final court = Path()
    ..moveTo(26, 16)
    ..lineTo(46, 16)
    ..lineTo(58, 56)
    ..lineTo(14, 56)
    ..close();
  canvas.drawPath(court, stroke);
  canvas.drawLine(const Offset(22, 36), const Offset(50, 36), stroke);
  canvas.drawCircle(const Offset(40, 26), 3.5, _fill(color));
}

/// 洞口在下，方块从上面掉进去。
void _gulp(Canvas canvas, Color color) {
  final stroke = _stroke(color);
  final fill = _fill(color);
  canvas.drawCircle(const Offset(36, 46), 14, stroke);
  canvas.drawCircle(const Offset(36, 46), 5, fill);
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(30, 14, 12, 18),
      const Radius.circular(2),
    ),
    fill,
  );
}

/// 四格方块，左上角填实，表示合并后亮起的一格。
void _tiles(Canvas canvas, Color color) {
  final stroke = _stroke(color);
  final fill = _fill(color);
  const tile = 18.0;
  const gap = 4.0;
  const origin = 16.0;
  for (var row = 0; row < 2; row++) {
    for (var column = 0; column < 2; column++) {
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          origin + column * (tile + gap),
          origin + row * (tile + gap),
          tile,
          tile,
        ),
        const Radius.circular(2),
      );
      final filled = row == 0 && column == 0;
      canvas.drawRRect(rect, filled ? fill : stroke);
    }
  }
}
