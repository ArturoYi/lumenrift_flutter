import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'rules/match.dart';
import 'twenty48_theme.dart';

/// 500 基准下的内边距、间距和圆角，按棋盘边长同比缩放。
class BoardMetrics {
  /// [side] 是棋盘外边长。
  BoardMetrics(this.side)
    : pad = side * 15 / 500,
      gap = side * 15 / 500,
      cell = (side - 5 * (side * 15 / 500)) / 4,
      radius = side * 6 / 500;

  /// 外边长。
  final double side;

  /// 内边距，也是格子间距。
  final double pad;

  /// 格子间距。
  final double gap;

  /// 格子边长。500 的棋盘上是 106.25。
  final double cell;

  /// 棋盘和格子的圆角。
  final double radius;

  /// 第 [index] 行或列的起点。
  double offset(int index) => pad + index * (cell + gap);
}

/// 4×4 棋盘。
///
/// 空格子是静止的。[outcome] 非空时按 [progress] 画滑动、弹跳和出现，
/// 位移用 [Transform]，不改格子的布局。
class Twenty48Board extends StatelessWidget {
  /// [progress] 从 0 到 1，只在 [outcome] 非空时使用。
  const Twenty48Board({
    super.key,
    required this.side,
    required this.tiles,
    required this.outcome,
    required this.progress,
  });

  /// 棋盘边长。
  final double side;

  /// 静止时画出的方块。
  final List<Tile> tiles;

  /// 正在播放的这一步。没有动画时为 `null`。
  final MoveOutcome? outcome;

  /// 这一步动画的进度。
  final double progress;

  @override
  Widget build(BuildContext context) {
    final metrics = BoardMetrics(side);
    final children = <Widget>[
      for (var row = 0; row < Twenty48Match.size; row++)
        for (var column = 0; column < Twenty48Match.size; column++)
          Positioned(
            left: metrics.offset(column),
            top: metrics.offset(row),
            width: metrics.cell,
            height: metrics.cell,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Twenty48Theme.empty,
                borderRadius: BorderRadius.circular(metrics.radius),
              ),
            ),
          ),
    ];
    final outcome = this.outcome;
    if (outcome == null || !outcome.moved) {
      for (final tile in tiles) {
        children.add(
          _placed(
            metrics,
            id: tile.id,
            value: tile.value,
            row: tile.row,
            column: tile.col,
          ),
        );
      }
    } else {
      final travel = Curves.easeInOut.transform(
        (progress / Twenty48Motion.moveEnd).clamp(0.0, 1.0),
      );
      for (final motion in outcome.motions) {
        final painted = _motion(metrics, motion, travel);
        if (painted != null) {
          children.add(painted);
        }
      }
    }

    return Semantics(
      label: '棋盘',
      explicitChildNodes: true,
      child: SizedBox(
        width: side,
        height: side,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Twenty48Theme.board,
            borderRadius: BorderRadius.circular(metrics.radius),
          ),
          child: Stack(children: children),
        ),
      ),
    );
  }

  Widget? _motion(BoardMetrics metrics, TileMotion motion, double travel) {
    switch (motion.kind) {
      case TileMotionKind.mergeSource:
        if (progress >= Twenty48Motion.moveEnd) {
          return null;
        }
        return _moving(metrics, motion, travel, scale: 1, opacity: 1);
      case TileMotionKind.mergeResult:
        if (progress < Twenty48Motion.moveEnd) {
          return null;
        }
        return _moving(
          metrics,
          motion,
          1,
          scale: _popScale(progress),
          opacity: 1,
        );
      case TileMotionKind.spawn:
        final appear = _appear(progress);
        if (appear <= 0) {
          return null;
        }
        return _moving(metrics, motion, 1, scale: appear, opacity: appear);
      case TileMotionKind.slide:
        return _moving(metrics, motion, travel, scale: 1, opacity: 1);
    }
  }

  Widget _moving(
    BoardMetrics metrics,
    TileMotion motion,
    double travel, {
    required double scale,
    required double opacity,
  }) {
    final left = _lerp(
      metrics.offset(motion.fromCol),
      metrics.offset(motion.toCol),
      travel,
    );
    final top = _lerp(
      metrics.offset(motion.fromRow),
      metrics.offset(motion.toRow),
      travel,
    );
    return Positioned(
      key: ValueKey('${motion.kind.name}-${motion.id}'),
      left: 0,
      top: 0,
      child: Transform.translate(
        offset: Offset(left, top),
        child: Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: opacity.clamp(0, 1),
            child: _Face(
              value: motion.value,
              size: metrics.cell,
              radius: metrics.radius,
            ),
          ),
        ),
      ),
    );
  }

  Widget _placed(
    BoardMetrics metrics, {
    required int id,
    required int value,
    required int row,
    required int column,
  }) {
    return Positioned(
      key: ValueKey('tile-$id'),
      left: 0,
      top: 0,
      child: Transform.translate(
        offset: Offset(metrics.offset(column), metrics.offset(row)),
        child: _Face(value: value, size: metrics.cell, radius: metrics.radius),
      ),
    );
  }
}

double _lerp(double from, double to, double t) => from + (to - from) * t;

/// 合成弹跳：1 → 1.18 → 1。位移还没结束时由调用方先不画。
double _popScale(double progress) {
  if (progress >= Twenty48Motion.popEnd) {
    return 1;
  }
  final span = Twenty48Motion.popEnd - Twenty48Motion.moveEnd;
  final local = ((progress - Twenty48Motion.moveEnd) / span).clamp(0.0, 1.0);
  return 1 + 0.18 * math.sin(local * math.pi);
}

/// 新方块从 0 放大到 1。弹跳结束前返回 0。
double _appear(double progress) {
  if (progress < Twenty48Motion.popEnd) {
    return 0;
  }
  final span = 1 - Twenty48Motion.popEnd;
  final local = ((progress - Twenty48Motion.popEnd) / span).clamp(0.0, 1.0);
  return Curves.easeOut.transform(local);
}

/// 一个数字方块。
class _Face extends StatelessWidget {
  /// [size] 是格子边长，字号按它缩放。
  const _Face({required this.value, required this.size, required this.radius});

  final int value;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final tone = Twenty48Theme.tone(value);
    return Semantics(
      label: '$value',
      child: SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tone.background,
            borderRadius: BorderRadius.circular(radius),
            boxShadow: value < 4096
                ? null
                : const [
                    BoxShadow(
                      color: Color(0x663C3A32),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ],
          ),
          child: Padding(
            padding: EdgeInsets.all(size * 0.06),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$value',
                style: TextStyle(
                  color: tone.foreground,
                  fontSize: Twenty48Theme.fontSize(value, size),
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
