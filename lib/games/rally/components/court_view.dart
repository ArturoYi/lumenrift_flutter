import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../rally_game.dart';
import '../rally_theme.dart';
import '../rules/court_metrics.dart';
import '../rules/court_projection.dart';
import '../rules/rally_run.dart';

/// 把 [RallyRun] 画成一条纵深球场。位置先投影，再画到画面上。
class CourtView extends Component with HasGameReference<RallyGame> {
  final Paint _court = Paint()..color = RallyTheme.court;
  final Paint _inner = Paint()..color = RallyTheme.courtInner;
  final Paint _line = Paint()
    ..color = RallyTheme.line
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  final Paint _net = Paint()..color = RallyTheme.line.withValues(alpha: 0.85);
  final Paint _marker = Paint()
    ..color = RallyTheme.marker
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  final Paint _body = Paint()..color = RallyTheme.shell;
  final Paint _dome = Paint()..color = RallyTheme.dome;
  final Paint _ball = Paint()..color = RallyTheme.ball;
  final Paint _flash = Paint()
    ..color = RallyTheme.flash.withValues(alpha: 0.55);
  final Paint _board = Paint()..color = RallyTheme.board;
  final TextPainter _text = TextPainter(textDirection: TextDirection.ltr);

  @override
  void onRemove() {
    _text.dispose();
    super.onRemove();
  }

  @override
  void render(Canvas canvas) {
    final view = Size(game.size.x, game.size.y);
    if (view.width <= 0 || view.height <= 0) {
      return;
    }
    _paintCourt(canvas, view);
    _paintLines(canvas, view);
    _paintNet(canvas, view);
    _paintMarker(canvas, view);
    final run = game.run;
    _paintCar(canvas, view, run.opponentX, CourtMetrics.opponentZ);
    if (run.live || run.gap > 0) {
      _paintBall(canvas, view, run);
    }
    _paintCar(canvas, view, run.playerX, CourtMetrics.playerZ);
    _paintBoard(canvas, view, run);
  }

  void _paintCourt(Canvas canvas, Size view) {
    final outer = _ground(view, CourtMetrics.halfWidth, 0, CourtMetrics.length);
    canvas.drawPath(outer, _court);
    final inner = _ground(
      view,
      CourtMetrics.halfWidth - 0.45,
      0.7,
      CourtMetrics.length - 0.7,
    );
    canvas.drawPath(inner, _inner);
  }

  void _paintLines(Canvas canvas, Size view) {
    _stroke(
      canvas,
      view,
      -CourtMetrics.halfWidth,
      0,
      CourtMetrics.halfWidth,
      0,
    );
    _stroke(
      canvas,
      view,
      -CourtMetrics.halfWidth,
      CourtMetrics.length,
      CourtMetrics.halfWidth,
      CourtMetrics.length,
    );
    _stroke(
      canvas,
      view,
      -CourtMetrics.halfWidth,
      0,
      -CourtMetrics.halfWidth,
      CourtMetrics.length,
    );
    _stroke(
      canvas,
      view,
      CourtMetrics.halfWidth,
      0,
      CourtMetrics.halfWidth,
      CourtMetrics.length,
    );
    _stroke(
      canvas,
      view,
      -CourtMetrics.halfWidth,
      4.6,
      CourtMetrics.halfWidth,
      4.6,
    );
    _stroke(
      canvas,
      view,
      -CourtMetrics.halfWidth,
      13.4,
      CourtMetrics.halfWidth,
      13.4,
    );
    _stroke(canvas, view, 0, 4.6, 0, 13.4);
  }

  void _paintNet(Canvas canvas, Size view) {
    final path = Path();
    final corners = [
      _point(view, -4.3, 0, CourtMetrics.netZ),
      _point(view, 4.3, 0, CourtMetrics.netZ),
      _point(view, 4.3, CourtMetrics.netHeight, CourtMetrics.netZ),
      _point(view, -4.3, CourtMetrics.netHeight, CourtMetrics.netZ),
    ];
    path.moveTo(corners.first.x, corners.first.y);
    for (final corner in corners.skip(1)) {
      path.lineTo(corner.x, corner.y);
    }
    path.close();
    canvas.drawPath(path, _net);
  }

  void _paintMarker(Canvas canvas, Size view) {
    final landing = game.run.marker;
    if (landing == null) {
      return;
    }
    final center = _point(view, landing.x, 0, landing.z);
    final radius = math.max(6.0, center.scale * 0.42);
    canvas.drawCircle(Offset(center.x, center.y), radius, _marker);
  }

  void _paintCar(Canvas canvas, Size view, double x, double z) {
    final ground = _point(view, x, 0, z);
    final width = math.max(10.0, ground.scale * 1.2);
    final height = width * 0.62;
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(ground.x, ground.y - height * 0.35),
        width: width,
        height: height,
      ),
      Radius.circular(width * 0.2),
    );
    canvas.drawRRect(body, _body);
    canvas.drawCircle(
      Offset(ground.x, ground.y - height * 0.85),
      width * 0.28,
      _dome,
    );
  }

  void _paintBall(Canvas canvas, Size view, RallyRun run) {
    final center = _point(view, run.ball.x, run.ball.y, run.ball.z);
    final radius = math.max(4.0, center.scale * 0.32);
    if (run.flash > 0) {
      canvas.drawCircle(Offset(center.x, center.y), radius * 2.1, _flash);
    }
    canvas.drawCircle(Offset(center.x, center.y), radius, _ball);
  }

  void _paintBoard(Canvas canvas, Size view, RallyRun run) {
    final anchor = _point(view, 0, 2.4, 17.4);
    final width = math.min(view.width * 0.56, 240.0);
    final room = math.max(0.0, view.width - width);
    final minLeft = math.min(72.0, room);
    final left = (anchor.x - width / 2).clamp(minLeft, room).toDouble();
    final lowest = math.max(8.0, view.height * 0.34);
    final top = (anchor.y - 96).clamp(8.0, lowest).toDouble();
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, width, 96),
      const Radius.circular(8),
    );
    canvas.drawRRect(rect, _board);
    final speed = run.ball.speed;
    final score = run.score;
    _text.text = TextSpan(
      style: RallyTheme.score,
      children: [
        TextSpan(text: '${score.playerGames}  -  ${score.opponentGames}\n'),
        TextSpan(
          text:
              '${score.label(CourtSide.player)}  -  ${score.label(CourtSide.opponent)}\n',
        ),
        TextSpan(
          style: RallyTheme.boardHint,
          text:
              '甜区 ${run.criticalPercent}%   速度 ${speed.toStringAsFixed(1)}   力量 ${run.power}/10',
        ),
      ],
    );
    _text.layout(maxWidth: width - 16);
    _text.paint(canvas, Offset(left + (width - _text.width) / 2, top + 12));
  }

  Path _ground(Size view, double half, double near, double far) {
    final corners = [
      _point(view, -half, 0, near),
      _point(view, half, 0, near),
      _point(view, half, 0, far),
      _point(view, -half, 0, far),
    ];
    final path = Path()..moveTo(corners.first.x, corners.first.y);
    for (final corner in corners.skip(1)) {
      path.lineTo(corner.x, corner.y);
    }
    path.close();
    return path;
  }

  void _stroke(
    Canvas canvas,
    Size view,
    double x1,
    double z1,
    double x2,
    double z2,
  ) {
    final from = _point(view, x1, 0, z1);
    final to = _point(view, x2, 0, z2);
    canvas.drawLine(Offset(from.x, from.y), Offset(to.x, to.y), _line);
  }

  CourtPoint _point(Size view, double x, double y, double z) {
    return CourtProjection.project(
      x: x,
      y: y,
      z: z,
      viewWidth: view.width,
      viewHeight: view.height,
    );
  }
}
