import 'dart:math' as math;

import 'court_metrics.dart';
import 'shot_depth.dart';

/// 球场上的一侧。
enum CourtSide {
  /// 近端，玩家。
  player,

  /// 远端，对手。
  opponent,
}

/// 一次积分里发生的事。同一拍里可以同时有落地和击球。
class RallyMoment {
  /// 球落地。
  bool bounced = false;

  /// 玩家把球打回去了。
  bool playerHit = false;

  /// 对手把球打回来了。
  bool opponentHit = false;

  /// 玩家这一拍打在甜区。
  bool critical = false;

  /// 这一分结束了。
  bool point = false;

  /// 这一局结束了。
  bool game = false;
}

/// 下一落点。
class Landing {
  /// 落点横向 [x]、纵深 [z]。
  const Landing(this.x, this.z);

  /// 横向位置。
  final double x;

  /// 纵深。
  final double z;
}

/// 球的位置和速度。
class RallyBall {
  /// 横向。
  double x = 0;

  /// 高度。
  double y = 0;

  /// 纵深。
  double z = 0;

  /// 横向速度。
  double vx = 0;

  /// 竖直速度，向上为正。
  double vy = 0;

  /// 纵深速度，朝对手为正。
  double vz = 0;

  /// 水平速度的大小。
  double get speed => math.sqrt(vx * vx + vz * vz);
}

/// 一局的网球计分。不到 3 分（40）时直接累加；双方都到 40 后走占先。
class RallyScore {
  /// 玩家的分，0 到 3 对应 0、15、30、40。
  int playerPoints = 0;

  /// 对手的分。
  int opponentPoints = 0;

  /// 占先。1 是玩家，−1 是对手，0 是没有占先。
  int advantage = 0;

  /// 这一局已经结束。
  bool over = false;

  /// 结束时玩家赢了。
  bool playerWon = false;

  /// 玩家赢下的局数。这一版最多 1。
  int playerGames = 0;

  /// 对手赢下的局数。
  int opponentGames = 0;

  /// 把一分判给 [side]。局已结束时不再计。
  void pointTo(CourtSide side) {
    if (over) {
      return;
    }
    final playerScored = side == CourtSide.player;
    if (playerPoints >= 3 && opponentPoints >= 3) {
      final mark = playerScored ? 1 : -1;
      if (advantage == 0) {
        advantage = mark;
      } else if (advantage == mark) {
        _finish(playerScored);
      } else {
        advantage = 0;
      }
      return;
    }
    if (playerScored) {
      playerPoints += 1;
    } else {
      opponentPoints += 1;
    }
    if (playerPoints >= 4 && playerPoints - opponentPoints >= 2) {
      _finish(true);
    } else if (opponentPoints >= 4 && opponentPoints - playerPoints >= 2) {
      _finish(false);
    }
  }

  /// [side] 现在的分数文字。占先时是 AD。
  String label(CourtSide side) {
    final ahead = side == CourtSide.player ? advantage > 0 : advantage < 0;
    if (ahead) {
      return 'AD';
    }
    final points = side == CourtSide.player ? playerPoints : opponentPoints;
    return switch (points) {
      0 => '0',
      1 => '15',
      2 => '30',
      _ => '40',
    };
  }

  void _finish(bool player) {
    over = true;
    playerWon = player;
    if (player) {
      playerGames = 1;
    } else {
      opponentGames = 1;
    }
  }
}

/// 一局「对拉」的球、回合和计分。不依赖 Flame，测试可以直接推它。
///
/// 球按抛物线飞到落点，落地后继续。击球发生在各自的纵深平面上。
/// 同一侧第二次落地，或球出界、下网，这一分结束。
class RallyRun {
  /// 当前选择的回球深度。
  ShotDepth depth = ShotDepth.mid;

  /// 拍面角度。正数关闭，负数打开。
  double angle = CourtMetrics.angleDefault;

  /// 玩家的横向位置。
  double playerX = 0;

  /// 对手的横向位置。
  double opponentX = 0;

  /// 场上的球。开局前停在对手手上。
  final RallyBall ball = RallyBall()
    ..y = CourtMetrics.serveY
    ..z = CourtMetrics.opponentZ;

  /// 这一局的比分。
  final RallyScore score = RallyScore();

  /// 球还在这一分里飞。
  bool live = false;

  /// 上一次把球打出去的一侧。
  CourtSide lastHit = CourtSide.opponent;

  /// 这一拍已经落地的次数。
  int bounces = 0;

  /// 这一分里双方打回去的拍数，不含发球。
  int rally = 0;

  /// 本局最长的一分回合。
  int longest = 0;

  /// 玩家上一拍的甜区程度，0 到 100。
  int criticalPercent = 0;

  /// 玩家上一拍的力量，0 到 10。
  int power = 0;

  /// 甜区闪光还剩多少秒。
  double flash = 0;

  /// 下一分开始前还要等的时间。
  double gap = 0;

  final List<double> _aims = const [-2.2, 1.6, -0.9, 2.4, 0.5];
  var _aim = 0;

  /// 球飞向玩家时的下一落点。其它时候没有标记。
  Landing? get marker {
    if (!live || lastHit != CourtSide.opponent) {
      return null;
    }
    return predict();
  }

  /// 从对手发球开始这一局。
  void begin() {
    depth = ShotDepth.mid;
    angle = CourtMetrics.angleDefault;
    playerX = 0;
    opponentX = 0;
    score.playerPoints = 0;
    score.opponentPoints = 0;
    score.advantage = 0;
    score.over = false;
    score.playerWon = false;
    score.playerGames = 0;
    score.opponentGames = 0;
    rally = 0;
    longest = 0;
    criticalPercent = 0;
    power = 0;
    flash = 0;
    gap = 0;
    _aim = 0;
    _serve();
  }

  /// 把玩家放到 [x]，并限制在边线内。
  void place(double x) {
    final limit = CourtMetrics.halfWidth - 0.35;
    playerX = x.clamp(-limit, limit).toDouble();
  }

  /// 往前推 [dt] 秒。局已结束时什么也不发生。
  RallyMoment step(double dt) {
    final moment = RallyMoment();
    if (score.over) {
      return moment;
    }
    if (gap > 0) {
      gap -= dt;
      if (gap <= 0) {
        gap = 0;
        _serve();
      }
      return moment;
    }
    if (flash > 0) {
      flash = math.max(0, flash - dt);
    }
    var left = dt;
    var guard = 0;
    while (left > 1e-5 && live && guard < 24) {
      guard += 1;
      final used = _slice(left, moment);
      if (used <= 1e-8) {
        break;
      }
      left -= used;
      if (moment.point) {
        break;
      }
    }
    return moment;
  }

  /// 按当前速度，球下一次碰到地面的位置。飞不回去时返回 `null`。
  Landing? predict() {
    final time = _timeToGround();
    if (time == null) {
      return null;
    }
    return Landing(ball.x + ball.vx * time, ball.z + ball.vz * time);
  }

  void _serve() {
    final aim = _nextAim();
    live = true;
    bounces = 0;
    rally = 0;
    lastHit = CourtSide.opponent;
    ball.x = aim;
    ball.y = CourtMetrics.serveY;
    ball.z = CourtMetrics.opponentZ;
    ball.vx = 0;
    ball.vz = 0;
    ball.vy = 0;
    _launch(
      targetX: aim,
      targetZ: CourtMetrics.serveBounceZ,
      flight: CourtMetrics.serveFlight,
    );
  }

  double _slice(double dt, RallyMoment moment) {
    final next = _soonest(dt);
    if (next == null) {
      _track(dt);
      _fly(dt);
      return dt;
    }
    _track(next.time);
    _fly(next.time);
    next.apply(moment);
    return next.time;
  }

  _Event? _soonest(double dt) {
    _Event? best;
    void offer(
      double? time,
      void Function(RallyMoment moment) apply,
      int rank,
    ) {
      if (time == null || time > dt) {
        return;
      }
      if (best == null ||
          time < best!.time - 1e-8 ||
          ((time - best!.time).abs() <= 1e-8 && rank < best!.rank)) {
        best = _Event(time, rank, apply);
      }
    }

    offer(_crossTime(CourtMetrics.netZ), _net, 1);
    offer(_timeToGround(), _bounce, 2);
    if (lastHit == CourtSide.opponent && ball.vz < 0) {
      offer(
        _crossTime(CourtMetrics.playerZ),
        (moment) => _hit(CourtSide.player, moment),
        0,
      );
    }
    if (lastHit == CourtSide.player && ball.vz > 0) {
      offer(
        _crossTime(CourtMetrics.opponentZ),
        (moment) => _hit(CourtSide.opponent, moment),
        0,
      );
    }
    offer(_exitTime(), _out, 3);
    return best;
  }

  void _fly(double time) {
    ball.x += ball.vx * time;
    ball.z += ball.vz * time;
    ball.y += ball.vy * time - 0.5 * CourtMetrics.gravity * time * time;
    ball.vy -= CourtMetrics.gravity * time;
  }

  void _track(double time) {
    if (lastHit != CourtSide.player) {
      return;
    }
    final landing = predict();
    if (landing == null) {
      return;
    }
    final maxStep = CourtMetrics.opponentSpeed * time;
    final delta = landing.x - opponentX;
    if (delta.abs() <= maxStep) {
      opponentX = landing.x;
    } else {
      opponentX += maxStep * delta.sign;
    }
  }

  void _bounce(RallyMoment moment) {
    ball.y = 0;
    ball.vy = -ball.vy * CourtMetrics.restitution;
    final outside =
        ball.x.abs() > CourtMetrics.halfWidth ||
        ball.z < 0 ||
        ball.z > CourtMetrics.length;
    if (outside) {
      _endPoint(_other(lastHit), moment);
      return;
    }
    bounces += 1;
    moment.bounced = true;
    if (bounces >= 2) {
      _endPoint(lastHit, moment);
    }
  }

  void _net(RallyMoment moment) {
    if (ball.y < CourtMetrics.netHeight) {
      _endPoint(_other(lastHit), moment);
      return;
    }
    ball.z += ball.vz.sign * 1e-4;
  }

  void _out(RallyMoment moment) {
    if (bounces >= 1) {
      _endPoint(lastHit, moment);
    } else {
      _endPoint(_other(lastHit), moment);
    }
  }

  void _hit(CourtSide side, RallyMoment moment) {
    final racket = side == CourtSide.player ? playerX : opponentX;
    final height = ball.y;
    final reached =
        (ball.x - racket).abs() <= CourtMetrics.reach &&
        height >= CourtMetrics.hitMin &&
        height <= CourtMetrics.hitMax;
    if (!reached) {
      ball.z += ball.vz.sign * 1e-4;
      return;
    }
    final delta = (height - CourtMetrics.sweetHeight).abs();
    final critical = delta <= CourtMetrics.criticalBand;
    if (side == CourtSide.player) {
      final flight = CourtMetrics.flightFor(depth, angle);
      _launch(targetX: 0, targetZ: depth.bounceZ, flight: flight);
      final closeness = (1 - delta / CourtMetrics.criticalBand).clamp(0.0, 1.0);
      criticalPercent = (closeness * 100).round();
      power = _power(ball.speed);
      rally += 1;
      moment.playerHit = true;
      moment.critical = critical;
      if (critical) {
        flash = 0.28;
      }
    } else {
      _launch(
        targetX: _nextAim(),
        targetZ: CourtMetrics.serveBounceZ,
        flight: CourtMetrics.serveFlight,
      );
      rally += 1;
      moment.opponentHit = true;
    }
    lastHit = side;
    bounces = 0;
  }

  void _launch({
    required double targetX,
    required double targetZ,
    required double flight,
  }) {
    final time = flight <= 0.05 ? 0.05 : flight;
    ball.vx = (targetX - ball.x) / time;
    ball.vz = (targetZ - ball.z) / time;
    ball.vy = -ball.y / time + 0.5 * CourtMetrics.gravity * time;
  }

  void _endPoint(CourtSide winner, RallyMoment moment) {
    if (!live) {
      return;
    }
    if (rally > longest) {
      longest = rally;
    }
    rally = 0;
    live = false;
    ball.vx = 0;
    ball.vy = 0;
    ball.vz = 0;
    score.pointTo(winner);
    moment.point = true;
    if (score.over) {
      moment.game = true;
      gap = 0;
    } else {
      gap = CourtMetrics.pointGap;
    }
  }

  double? _timeToGround() {
    if (ball.y <= 0 && ball.vy <= 0) {
      return null;
    }
    final discriminant =
        ball.vy * ball.vy + 2 * CourtMetrics.gravity * math.max(ball.y, 0);
    return (ball.vy + math.sqrt(discriminant)) / CourtMetrics.gravity;
  }

  double? _crossTime(double plane) {
    if (ball.vz == 0) {
      return null;
    }
    final time = (plane - ball.z) / ball.vz;
    if (time < -1e-6) {
      return null;
    }
    // 刚好停在平面上时也要判定，否则这一步会穿过去。
    if (time <= 1e-5) {
      return 1e-5;
    }
    return time;
  }

  double? _exitTime() {
    double? time;
    void offer(double candidate) {
      if (candidate <= 1e-5) {
        return;
      }
      if (time == null || candidate < time!) {
        time = candidate;
      }
    }

    if (ball.vz < 0) {
      offer((0 - ball.z) / ball.vz);
    } else if (ball.vz > 0) {
      offer((CourtMetrics.length - ball.z) / ball.vz);
    }
    if (ball.vx < 0) {
      offer((-CourtMetrics.halfWidth - ball.x) / ball.vx);
    } else if (ball.vx > 0) {
      offer((CourtMetrics.halfWidth - ball.x) / ball.vx);
    }
    return time;
  }

  double _nextAim() {
    final aim = _aims[_aim % _aims.length];
    _aim += 1;
    return aim;
  }

  int _power(double speed) {
    return ((speed - 8) / 1.1).round().clamp(0, 10).toInt();
  }

  CourtSide _other(CourtSide side) {
    return side == CourtSide.player ? CourtSide.opponent : CourtSide.player;
  }
}

class _Event {
  _Event(this.time, this.rank, this.apply);

  final double time;
  final int rank;
  final void Function(RallyMoment moment) apply;
}
