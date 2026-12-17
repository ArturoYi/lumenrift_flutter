import 'dart:math' as math;

import 'floor_plan.dart';
import 'shaft_metrics.dart';

/// 一次积分的结果。给画面决定要不要震动、闪线、结束。
class ShaftStep {
  /// 三个标志都省略时，这一拍什么也没发生。
  const ShaftStep({
    this.coin = false,
    this.tierUp = false,
    this.caught = false,
  });

  /// 这一拍至少收下了一枚金币。
  final bool coin;

  /// 分数跨过了 20 的倍数，红线永久加快一档。
  final bool tierUp;

  /// 红线的井内 Y 已经大于小球。
  final bool caught;

  /// 没有发生金币、升档或被追上。
  static const idle = ShaftStep();
}

/// 一局「下坠」的积分。不依赖 Flame，测试可以直接推它。
///
/// 井壁是静止的。小球受重力下落，左右是 `-1 / 0 / 1` 的开关。
/// 撞砖只把球挡住。红线按深度和档位向下走，取景被红线推着，
/// 使红线永远画在屏幕中线以上。中线以下是被追上之前的缓冲。
///
/// 取景在小球越过 [ShaftMetrics.cameraArm] 之前停在井口，避免开局跳动。
class ShaftRun {
  /// [random] 只用于楼层。 [createFloor] 缺省时用 [buildFloor]。
  ShaftRun({
    math.Random? random,
    FloorPlan Function(int index, double y, math.Random random)? createFloor,
  }) : _random = random ?? math.Random(),
       _createFloor = createFloor ?? _defaultFloor;

  final math.Random _random;
  final FloorPlan Function(int index, double y, math.Random random)
  _createFloor;

  /// 当前还留在井里的层，按 [FloorPlan.y] 从小到大。
  final List<FloorPlan> floors = [];

  /// 小球中心。
  double ballX = ShaftMetrics.fieldWidth / 2;

  /// 小球中心，向下为正。
  double ballY = 0;

  /// 竖直速度，向下为正，像素/秒。
  double ballVy = 0;

  /// 本局金币。
  int score = 0;

  /// 红线的井内 Y。
  double lineY = 0;

  /// 取景框顶部的井内 Y。只增不减。
  double cameraY = 0;

  /// 小球已经越过启动深度。
  bool cameraArmed = false;

  /// 红线已经越过小球。之后 [step] 不再积分。
  bool over = false;

  /// 升档闪光还剩多少秒。
  double lineFlash = 0;

  double _viewHeight = 0;
  double _lived = 0;
  double _pitch = 0;
  double _maxDepth = 0;
  int _nextIndex = 0;
  int _passed = 0;

  /// 当前取景能看到的井高。
  double get viewHeight => _viewHeight;

  /// 已经完全落过的层数。站在上面的那一层不算。
  int get depth {
    var count = _passed;
    final bottom = ShaftMetrics.brickThickness;
    for (final floor in floors) {
      if (floor.y + bottom < ballY) {
        count += 1;
      }
    }
    return count;
  }

  /// 红线已经永久加上的档数。
  int get tier => score ~/ ShaftMetrics.pointsPerTier;

  /// 红线正在逼近小球。
  ///
  /// 开局 [ShaftMetrics.catchArm] 秒内为假：井口处球和线本来就挨着。
  /// 之后两者的间隙不大于一层的 [ShaftMetrics.catchFloors] 倍，线还在球上方，才为真。
  bool get closing {
    if (over || _lived < ShaftMetrics.catchArm || _pitch <= 0) {
      return false;
    }
    final gap = ballY - lineY;
    final limit = _pitch * ShaftMetrics.catchFloors;
    return gap >= 0 && gap <= limit;
  }

  /// 按 [viewHeight] 重新摆一局。层距在这一刻锁定。
  void reset({required double viewHeight}) {
    if (!viewHeight.isFinite || viewHeight <= 0) {
      return;
    }
    _viewHeight = viewHeight;
    _pitch = ShaftMetrics.pitchFor(viewHeight);
    ballX = ShaftMetrics.fieldWidth / 2;
    ballY = math.max(ShaftMetrics.ballRadius + 4, _pitch * 0.42);
    ballVy = 0;
    score = 0;
    lineY = 0;
    cameraY = 0;
    cameraArmed = false;
    over = false;
    lineFlash = 0;
    _lived = 0;
    _maxDepth = ballY;
    _nextIndex = 0;
    _passed = 0;
    floors.clear();
    _fill();
  }

  /// 进行中改变井高，例如转屏。已生成的层留在原地。
  void adoptView(double viewHeight) {
    if (!viewHeight.isFinite || viewHeight <= 0) {
      return;
    }
    _viewHeight = viewHeight;
    _keepLineInUpperHalf();
  }

  /// 向前积分 [dt] 秒。[inputX] 为负向左，为正向右，0 不动。
  ///
  /// 长帧会拆成不超过 [ShaftMetrics.maxStep] 的几拍，并在被追上时停住。
  ShaftStep step(double dt, {required int inputX}) {
    if (over || _viewHeight <= 0 || !dt.isFinite || dt <= 0) {
      return ShaftStep.idle;
    }
    final direction = inputX < 0 ? -1 : (inputX > 0 ? 1 : 0);
    var left = math.min(dt, 0.1);
    var coin = false;
    var tierUp = false;
    while (left > 0) {
      final slice = math.min(left, ShaftMetrics.maxStep);
      left -= slice;
      final piece = _slice(slice, direction);
      coin = coin || piece.coin;
      tierUp = tierUp || piece.tierUp;
      if (piece.caught) {
        return ShaftStep(coin: coin, tierUp: tierUp, caught: true);
      }
    }
    return ShaftStep(coin: coin, tierUp: tierUp);
  }

  ShaftStep _slice(double dt, int direction) {
    _lived += dt;
    _slide(dt, direction);
    _fall(dt);
    final before = tier;
    final gained = _collect();
    score += gained;
    final tierUp = tier > before;
    if (tierUp) {
      lineFlash = ShaftMetrics.tierFlash;
    } else if (lineFlash > 0) {
      lineFlash = math.max(0, lineFlash - dt);
    }
    _chase(dt);
    _fill();
    if (lineY > ballY) {
      over = true;
      return ShaftStep(coin: gained > 0, tierUp: tierUp, caught: true);
    }
    return ShaftStep(coin: gained > 0, tierUp: tierUp);
  }

  void _slide(double dt, int direction) {
    if (direction != 0) {
      ballX += direction * ShaftMetrics.moveSpeed * dt;
    }
    ballX = ballX.clamp(
      ShaftMetrics.ballRadius,
      ShaftMetrics.fieldWidth - ShaftMetrics.ballRadius,
    );
    _eject();
    ballX = ballX.clamp(
      ShaftMetrics.ballRadius,
      ShaftMetrics.fieldWidth - ShaftMetrics.ballRadius,
    );
  }

  /// 球心已经嵌进砖里时，把它推到这截砖的左边或右边，取更近的一侧。
  void _eject() {
    for (final floor in floors) {
      if (!_overlapsVertically(ballY, floor)) {
        continue;
      }
      final (start, end) = _columnRange(ballX);
      var minColumn = ShaftMetrics.columns;
      var maxColumn = -1;
      for (var column = start; column <= end; column++) {
        if (!floor.solidAt(column)) {
          continue;
        }
        if (column < minColumn) {
          minColumn = column;
        }
        if (column > maxColumn) {
          maxColumn = column;
        }
      }
      if (maxColumn < 0) {
        continue;
      }
      final exitLeft = minColumn * ShaftMetrics.cell - ShaftMetrics.ballRadius;
      final exitRight =
          (maxColumn + 1) * ShaftMetrics.cell + ShaftMetrics.ballRadius;
      final next = (ballX - exitLeft) <= (exitRight - ballX)
          ? exitLeft
          : exitRight;
      ballX = next.clamp(
        ShaftMetrics.ballRadius,
        ShaftMetrics.fieldWidth - ShaftMetrics.ballRadius,
      );
    }
  }

  /// 扫过砖的顶面。上一拍还在砖顶之上、这一拍已经压到，并且球身盖住砖，就落在顶上。
  void _fall(double dt) {
    final from = ballY;
    ballVy = math.min(
      ShaftMetrics.maxFallSpeed,
      ballVy + ShaftMetrics.gravity * dt,
    );
    ballY += ballVy * dt;
    for (final floor in floors) {
      final top = floor.y;
      if (from + ShaftMetrics.ballRadius > top) {
        continue;
      }
      if (ballY + ShaftMetrics.ballRadius < top) {
        continue;
      }
      if (!_coversSolid(ballX, floor)) {
        continue;
      }
      ballY = top - ShaftMetrics.ballRadius;
      ballVy = 0;
      return;
    }
  }

  int _collect() {
    final reach = ShaftMetrics.ballRadius + ShaftMetrics.coinRadius;
    final reachSquared = reach * reach;
    var gained = 0;
    for (final floor in floors) {
      if (floor.coins.isEmpty) {
        continue;
      }
      final taken = <int>[];
      for (final column in floor.coins) {
        final centerX = (column + 0.5) * ShaftMetrics.cell;
        final centerY = floor.y - ShaftMetrics.coinRadius;
        final dx = ballX - centerX;
        final dy = ballY - centerY;
        if (dx * dx + dy * dy <= reachSquared) {
          taken.add(column);
        }
      }
      for (final column in taken) {
        floor.coins.remove(column);
        gained += 1;
      }
    }
    return gained;
  }

  void _chase(double dt) {
    _maxDepth = math.max(_maxDepth, ballY);
    final speed =
        ShaftMetrics.lineBaseSpeed +
        ShaftMetrics.lineDepthGain * _maxDepth +
        ShaftMetrics.lineTierSpeed * tier;
    lineY += speed * dt;
    final arm = _viewHeight * ShaftMetrics.cameraArm;
    if (!cameraArmed && ballY > arm) {
      cameraArmed = true;
    }
    _keepLineInUpperHalf();
  }

  /// 未启动时把红线钉在首屏中线。启动后只把取景向下推，红线的屏幕位置不超过中线。
  void _keepLineInUpperHalf() {
    if (_viewHeight <= 0) {
      return;
    }
    final mid = _viewHeight / 2;
    if (!cameraArmed) {
      if (lineY > mid) {
        lineY = mid;
      }
      return;
    }
    final follow = ballY - _viewHeight * ShaftMetrics.ballAnchor;
    final push = lineY - mid;
    final desired = math.max(0.0, math.max(follow, push));
    if (desired > cameraY) {
      cameraY = desired;
    }
  }

  void _fill() {
    if (_pitch <= 0) {
      return;
    }
    final behind = cameraY - _pitch;
    floors.removeWhere((floor) {
      final gone = floor.y + ShaftMetrics.brickThickness < behind;
      if (gone) {
        _passed += 1;
      }
      return gone;
    });
    final ahead = cameraY + _viewHeight + _pitch * 2;
    while (floors.isEmpty || floors.last.y < ahead) {
      final index = _nextIndex;
      _nextIndex += 1;
      floors.add(_createFloor(index, _pitch * (index + 1), _random));
    }
  }

  bool _overlapsVertically(double y, FloorPlan floor) {
    final top = y - ShaftMetrics.ballRadius;
    final bottom = y + ShaftMetrics.ballRadius;
    return bottom > floor.y + 0.001 &&
        top < floor.y + ShaftMetrics.brickThickness;
  }

  bool _coversSolid(double x, FloorPlan floor) {
    final (start, end) = _columnRange(x);
    for (var column = start; column <= end; column++) {
      if (floor.solidAt(column)) {
        return true;
      }
    }
    return false;
  }

  (int, int) _columnRange(double x) {
    final left = (x - ShaftMetrics.ballRadius) / ShaftMetrics.cell;
    final right = (x + ShaftMetrics.ballRadius - 0.001) / ShaftMetrics.cell;
    return (left.floor(), right.floor());
  }

  static FloorPlan _defaultFloor(int index, double y, math.Random random) {
    return buildFloor(index: index, y: y, random: random);
  }
}
