import 'dart:math' as math;

import 'city_metrics.dart';
import 'city_plan.dart';

/// 一件物件此刻的动作。
enum PropMotion {
  /// 稳稳站着。
  rest,

  /// 洞沿碰到了，但门槛还没到。
  wobble,

  /// 已经从边缘翻落，洞再移开也不取消。
  tip,

  /// 已经掉进洞里。
  gone,
}

/// 城区里一件会动的物件。尺寸来自 [spec]，动作随积分变化。
class CityProp {
  /// 按 [spec] 摆到城区里，一开始站着。
  CityProp(this.spec);

  /// 开局摆放。位置和门槛不再改变。
  final PropSpec spec;

  /// 当前动作。
  PropMotion motion = PropMotion.rest;

  /// 翻落进度，从 0 到 1。晃动时不用。
  double pose = 0;

  /// 晃动幅度，从 0 到 1。离开洞沿后收回。
  double amp = 0;

  /// 晃动相位，秒。画面用它摆动。
  double phase = 0;

  /// 稳定标识。
  String get id => spec.id;

  /// 角色。
  PropRole get role => spec.role;

  /// 底座中心的横向位置。
  double get x => spec.x;

  /// 底座中心的纵深。
  double get z => spec.z;

  /// 吞下所需的洞半径。
  double get span => spec.span;

  /// 吞下后增加的半径。
  double get growth => spec.growth;

  /// 底座半径。
  double get foot => spec.foot;

  /// 立面高度。
  double get height => spec.height;
}

/// 这一拍里一件被碰到或被吞下的物件。
class CityHit {
  /// [id] 和 [role] 在报出的那一拍抄下来。
  const CityHit(this.id, this.role);

  /// 物件标识。
  final String id;

  /// 物件角色。
  final PropRole role;
}

/// 一次积分的结果。画面和音效只读这里，不再改判定。
class CityStep {
  /// 没有吞噬、晃动或胜负时，三个列表都空着。
  const CityStep({
    this.swallowed = const [],
    this.wobbles = const [],
    this.finale = false,
    this.won = false,
    this.timedOut = false,
    this.radius = CityMetrics.startRadius,
    this.requiredRadius = CityMetrics.towerSpan,
    this.timeLeft = CityMetrics.roundSeconds,
  });

  /// 这一拍翻落完成的物件。
  final List<CityHit> swallowed;

  /// 这一拍才开始晃的物件。已经在晃的不重复报。
  final List<CityHit> wobbles;

  /// 这一拍咬住了摩天大楼，终局开始。
  final bool finale;

  /// 摩天大楼这一拍倒完。
  final bool won;

  /// 时间耗尽，而且大楼还没被咬住。
  final bool timedOut;

  /// 这一拍结束时的洞半径。
  final double radius;

  /// 吞下大楼所需的半径。超时结算用这个数。
  final double requiredRadius;

  /// 这一拍结束时剩余的秒数。
  final double timeLeft;

  /// 什么也没发生。半径和时间仍是当前值。
  static const idle = CityStep();
}

/// 一局「吞咽之城」的积分。不依赖 Flame，测试可以直接推它。
///
/// 洞是地面上的圆，物件立在原地。洞沿与底座相交时：
/// 半径够了就锁住翻落，不够就只晃。翻完才把增量加进半径。
/// 大楼一旦开始倾倒，就不再接受转向，倒计时也不再减少。
class CityRun {
  /// 按 [CityPlan.build] 摆城，洞放在起点。
  CityRun() {
    reset();
  }

  /// 还留在城区里的物件。吞下的仍在列表里，动作为 [PropMotion.gone]。
  final List<CityProp> props = [];

  /// 洞心的横向位置。
  double holeX = CityMetrics.startX;

  /// 洞心的纵深。
  double holeZ = CityMetrics.startZ;

  /// 洞半径。
  double radius = CityMetrics.startRadius;

  /// 剩余秒数。咬住大楼后停住。
  double timeLeft = CityMetrics.roundSeconds;

  var _over = false;
  late CityProp _tower;

  /// 回到开局。物件、半径和倒计时都重新摆。
  void reset() {
    props
      ..clear()
      ..addAll(CityPlan.build().map(CityProp.new));
    _tower = props.firstWhere((prop) => prop.role == PropRole.tower);
    holeX = CityMetrics.startX;
    holeZ = CityMetrics.startZ;
    radius = CityMetrics.startRadius;
    timeLeft = CityMetrics.roundSeconds;
    _over = false;
  }

  /// 推进一步。
  ///
  /// [aimX] 和 [aimZ] 各自在 -1 到 1，斜向长度超过 1 时会收成单位向量。
  /// [clock] 为假时不减少倒计时。终局由规则自己停表，与这个开关无关。
  /// 已经分出胜负后不再移动，也不再报新事件。
  CityStep step(
    double dt, {
    double aimX = 0,
    double aimZ = 0,
    bool clock = true,
  }) {
    if (_over || !dt.isFinite || dt <= 0) {
      return _snapshot();
    }

    if (_tower.motion != PropMotion.tip) {
      _move(aimX, aimZ, dt);
    }
    _clamp();

    final swallowed = <CityHit>[];
    final wobbles = <CityHit>[];
    var finale = false;

    for (final prop in props) {
      if (prop.motion == PropMotion.gone || prop.motion == PropMotion.tip) {
        continue;
      }
      if (!_hits(prop)) {
        if (prop.motion == PropMotion.wobble) {
          prop.amp = math.max(0, prop.amp - dt * CityMetrics.wobbleDecay);
          if (prop.amp == 0) {
            prop.motion = PropMotion.rest;
          } else {
            prop.phase += dt;
          }
        }
        continue;
      }
      if (radius + 1e-9 >= prop.span) {
        prop.motion = PropMotion.tip;
        prop.pose = 0;
        prop.amp = 0;
        if (prop.role == PropRole.tower) {
          finale = true;
        }
      } else if (prop.motion != PropMotion.wobble) {
        prop.motion = PropMotion.wobble;
        prop.amp = 1;
        wobbles.add(CityHit(prop.id, prop.role));
      } else {
        prop.amp = 1;
        prop.phase += dt;
      }
    }

    var won = false;
    for (final prop in props) {
      if (prop.motion != PropMotion.tip) {
        continue;
      }
      final duration = prop.role == PropRole.tower
          ? CityMetrics.towerTipSeconds
          : CityMetrics.tipSeconds;
      prop.pose += dt / duration;
      if (prop.pose < 1) {
        continue;
      }
      prop.pose = 1;
      prop.motion = PropMotion.gone;
      radius += prop.growth;
      swallowed.add(CityHit(prop.id, prop.role));
      if (prop.role == PropRole.tower) {
        won = true;
        _over = true;
      }
    }
    _clamp();

    var timedOut = false;
    final committed =
        _tower.motion == PropMotion.tip || _tower.motion == PropMotion.gone;
    if (!_over && !committed && clock) {
      timeLeft -= dt;
      if (timeLeft <= 0) {
        timeLeft = 0;
        timedOut = true;
        _over = true;
      }
    }

    return _snapshot(
      swallowed: swallowed,
      wobbles: wobbles,
      finale: finale,
      won: won,
      timedOut: timedOut,
    );
  }

  void _move(double aimX, double aimZ, double dt) {
    var x = aimX.isFinite ? aimX.clamp(-1.0, 1.0).toDouble() : 0.0;
    var z = aimZ.isFinite ? aimZ.clamp(-1.0, 1.0).toDouble() : 0.0;
    final length = math.sqrt(x * x + z * z);
    if (length > 1) {
      x /= length;
      z /= length;
    }
    holeX += x * CityMetrics.maxSpeed * dt;
    holeZ += z * CityMetrics.maxSpeed * dt;
  }

  void _clamp() {
    holeX = holeX.clamp(_low(CityMetrics.width), _high(CityMetrics.width));
    holeZ = holeZ.clamp(_low(CityMetrics.depth), _high(CityMetrics.depth));
  }

  double _low(double span) {
    if (radius * 2 >= span) {
      return span / 2;
    }
    return radius;
  }

  double _high(double span) {
    if (radius * 2 >= span) {
      return span / 2;
    }
    return span - radius;
  }

  bool _hits(CityProp prop) {
    final dx = prop.x - holeX;
    final dz = prop.z - holeZ;
    final reach = radius + prop.foot;
    return dx * dx + dz * dz <= reach * reach;
  }

  CityStep _snapshot({
    List<CityHit> swallowed = const [],
    List<CityHit> wobbles = const [],
    bool finale = false,
    bool won = false,
    bool timedOut = false,
  }) {
    return CityStep(
      swallowed: swallowed,
      wobbles: wobbles,
      finale: finale,
      won: won,
      timedOut: timedOut,
      radius: radius,
      requiredRadius: CityMetrics.towerSpan,
      timeLeft: timeLeft,
    );
  }
}
