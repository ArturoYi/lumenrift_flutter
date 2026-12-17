import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../fall_theme.dart';
import '../falldown_game.dart';
import '../rules/floor_plan.dart';
import '../rules/shaft_metrics.dart';
import '../rules/shaft_run.dart';

/// 把 [ShaftRun] 画进井里。位置用井内坐标，取景由游戏的摄像机平移。
///
/// 先画层数水印和砖，再盖上红线以上的绯红，最后画球和线，球始终看得清。
class ShaftView extends Component with HasGameReference<FalldownGame> {
  final Paint _brick = Paint()..color = FallTheme.brick;
  final Paint _serve = Paint()..color = FallTheme.brickTop;
  final Paint _shine = Paint()
    ..color = FallTheme.brickShine
    ..strokeWidth = 2;
  final Paint _coin = Paint()
    ..color = FallTheme.coin
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  final Paint _wash = Paint();
  final Paint _line = Paint()..strokeCap = ui.StrokeCap.square;
  final Paint _halo = Paint()
    ..color = FallTheme.line.withValues(alpha: 0.30)
    ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 16);
  final Paint _ball = Paint()..color = FallTheme.ball;
  final Paint _glint = Paint()..color = FallTheme.ballHot;
  final Paint _streak = Paint();
  final TextPainter _depthText = TextPainter(textDirection: TextDirection.ltr);

  int _paintedDepth = -1;
  int _toneTier = -1;
  double _paintedZoom = 0;

  @override
  void onRemove() {
    _depthText.dispose();
    super.onRemove();
  }

  @override
  void render(Canvas canvas) {
    final run = game.run;
    final zoom = game.camera.viewfinder.zoom;
    if (run.viewHeight <= 0 || zoom <= 0) {
      return;
    }

    final tone = FallTheme.floorTone(run.tier);
    if (run.tier != _toneTier) {
      _toneTier = run.tier;
      _paintedDepth = -1;
      _brick.color = tone.brick;
      _serve.color = tone.top;
      _shine.color = tone.shine;
      _coin.color = tone.coin;
    }
    if (game.phase == FallPhase.playing) {
      _paintDepth(canvas, run, zoom, tone);
    }
    for (final floor in run.floors) {
      _paintFloor(canvas, floor);
    }
    _paintBall(canvas, run);
    _paintLine(canvas, run, zoom);
  }

  void _paintDepth(
    Canvas canvas,
    ShaftRun run,
    double zoom,
    FallFloorTone tone,
  ) {
    final depth = run.depth;
    if (depth != _paintedDepth || (zoom - _paintedZoom).abs() > 0.01) {
      _paintedDepth = depth;
      _paintedZoom = zoom;
      _depthText.text = TextSpan(
        text: '$depth',
        style: TextStyle(
          color: tone.shine.withValues(alpha: 0.28),
          fontSize: 200 / zoom,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      );
      _depthText.layout();
    }
    _depthText.paint(
      canvas,
      Offset(
        (ShaftMetrics.fieldWidth - _depthText.width) / 2,
        run.cameraY + run.viewHeight * 0.5 - _depthText.height / 2,
      ),
    );
  }

  void _paintFloor(Canvas canvas, FloorPlan floor) {
    final fill = floor.index == 0 ? _serve : _brick;
    var start = -1;
    for (var column = 0; column <= ShaftMetrics.columns; column++) {
      final solid = column < ShaftMetrics.columns && floor.bricks[column];
      if (solid && start < 0) {
        start = column;
      } else if (!solid && start >= 0) {
        final rect = Rect.fromLTWH(
          start * ShaftMetrics.cell,
          floor.y,
          (column - start) * ShaftMetrics.cell,
          ShaftMetrics.brickThickness,
        );
        canvas.drawRect(rect, fill);
        canvas.drawLine(rect.topLeft, rect.topRight, _shine);
        start = -1;
      }
    }

    for (final column in floor.coins) {
      canvas.drawCircle(
        Offset(
          (column + 0.5) * ShaftMetrics.cell,
          floor.y - ShaftMetrics.coinRadius,
        ),
        ShaftMetrics.coinRadius,
        _coin,
      );
    }
  }

  void _paintBall(Canvas canvas, ShaftRun run) {
    final fall = (run.ballVy / ShaftMetrics.maxFallSpeed).clamp(0.0, 1.0);
    if (fall > 0.25) {
      for (var i = 3; i >= 1; i--) {
        _streak.color = FallTheme.ball.withValues(
          alpha: 0.16 * (4 - i) / 3 * fall,
        );
        canvas.drawCircle(
          Offset(run.ballX, run.ballY - i * 9 * fall),
          ShaftMetrics.ballRadius * (1 - i * 0.16),
          _streak,
        );
      }
    }
    final center = Offset(run.ballX, run.ballY);
    canvas.drawCircle(center, ShaftMetrics.ballRadius * 1.7, _halo);
    canvas.drawCircle(center, ShaftMetrics.ballRadius, _ball);
    canvas.drawCircle(
      center.translate(-4, -4),
      ShaftMetrics.ballRadius * 0.38,
      _glint,
    );
  }

  void _paintLine(Canvas canvas, ShaftRun run, double zoom) {
    final screenLine = run.lineY - run.cameraY;
    final mid = run.viewHeight / 2;
    if (screenLine < 0 || screenLine > mid + 0.5) {
      return;
    }
    final tension = mid <= 0 ? 0.0 : (screenLine / mid).clamp(0.0, 1.0);
    if (screenLine > 1) {
      _wash.shader = ui.Gradient.linear(
        Offset(0, run.cameraY),
        Offset(0, run.lineY),
        [
          FallTheme.line.withValues(alpha: 0.02),
          FallTheme.line.withValues(alpha: 0.05 + 0.30 * tension),
        ],
      );
      canvas.drawRect(
        Rect.fromLTWH(0, run.cameraY, ShaftMetrics.fieldWidth, screenLine),
        _wash,
      );
    }
    final flashing = run.lineFlash > 0;
    _line.color = flashing
        ? FallTheme.ballHot
        : FallTheme.line.withValues(alpha: 0.72 + 0.28 * tension);
    _line.strokeWidth = (flashing ? 5 : 2.5 + 2.5 * tension) / zoom;
    canvas.drawLine(
      Offset(0, run.lineY),
      Offset(ShaftMetrics.fieldWidth, run.lineY),
      _line,
    );
  }
}
