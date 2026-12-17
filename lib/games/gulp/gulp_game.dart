import 'dart:async';
import 'dart:math' as math;

import 'package:flame/events.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../platform/audio/audio_bus.dart';
import '../../platform/haptics/haptics.dart';
import '../../platform/storage/progress_store.dart';
import '../engine.dart';
import 'gulp_moments.dart';
import 'gulp_theme.dart';
import 'rules/city_metrics.dart';
import 'rules/city_plan.dart';
import 'rules/city_run.dart';

/// 一局「吞咽之城」所处的阶段。
enum GulpPhase {
  /// 标题遮罩。城区停在起点，不计时。
  title,

  /// 进行中。
  playing,

  /// 摩天大楼正在倾倒。计时停住，不再转向。
  finale,

  /// 大楼在倒计时结束前被吞下。
  won,

  /// 时间耗尽，洞还没够到大楼。
  shortfall,
}

/// 「吞咽之城」的一局状态。
///
/// 吞噬、晃动和倒计时在 [run] 里积分。外面的计时器调用 [update]，
/// 三维场景另画。轮盘方向由监听写入 [steer]，方向键写入 [onKeyEvent]。
/// 阶段、倒计时、半径或里程碑字幕变化时 [notifyListeners]，供遮罩刷新。
class GulpGame extends FlameGame with KeyboardEvents, ChangeNotifier {
  /// [progress] 保存胜利时剩下的秒数，文本是一位小数。
  /// 只在比已记下的剩余时间更准时覆盖。
  /// [haptics] 在吞下小东西时轻触，出租车、大楼和结算时用中等冲击。
  /// [audio] 播放吞噬、晃动、出租车、大楼、胜利和超时。缺省时这一局静音。
  GulpGame({
    ProgressStore? progress,
    this._haptics,
    this._audio,
    String gameId = 'gulp',
  }) : _progress = progress,
       _gameId = gameId,
       best = _readBest(progress, gameId);

  final ProgressStore? _progress;
  final Haptics? _haptics;
  final AudioScope? _audio;
  final String _gameId;
  final GulpMoments _moments = GulpMoments();

  /// 本局的积分。遮罩和测试读这里的半径和剩余时间。
  final CityRun run = CityRun();

  /// 当前阶段。初始为 [GulpPhase.title]。
  GulpPhase phase = GulpPhase.title;

  /// 这款游戏记下的最佳剩余秒数。还没有记录时是 0。
  double best;

  /// 正在显示的里程碑字幕。没有时为 `null`。
  GulpCallout? callout;

  double _stickX = 0;
  double _stickZ = 0;
  double _keysX = 0;
  double _keysZ = 0;
  double _calloutLeft = 0;
  int _shownTime = -1;
  int _shownRadius = -1;
  var _disposed = false;

  /// 剩余秒数。
  double get timeLeft => run.timeLeft;

  /// 当前洞半径。
  double get radius => run.radius;

  /// 吞下摩天大楼所需的半径。
  double get requiredRadius => CityMetrics.towerSpan;

  /// 还差多少半径。已经够到时为 0。
  double get gap => math.max(0, requiredRadius - radius);

  /// 洞半径相对大楼门槛的百分比，0 到 100。
  int get towerPercent => (radius / requiredRadius * 100).clamp(0, 100).round();

  /// 刚吞下的物件飘出的加数。画面读这里，规则不认识它。
  final List<GulpPop> pops = [];

  /// 画布清屏色。测试里的平面组件仍会铺这块颜色。
  @override
  Color backgroundColor() => GulpTheme.canvas;

  /// 清掉这一局的吞噬，从起点重新计时。
  void beginRun() {
    run.reset();
    phase = GulpPhase.playing;
    _moments.reset();
    callout = null;
    _calloutLeft = 0;
    _stickX = 0;
    _stickZ = 0;
    _keysX = 0;
    _keysZ = 0;
    pops.clear();
    _shownTime = -1;
    _shownRadius = -1;
    _emit();
  }

  /// 轮盘给出的地面方向。分量在 -1 到 1，右和深处为正。
  ///
  /// 非进行中时忽略。键盘方向仍然优先于轮盘。
  void steer(double x, double z) {
    if (phase != GulpPhase.playing) {
      return;
    }
    _stickX = x.isFinite ? x.clamp(-1.0, 1.0).toDouble() : 0;
    _stickZ = z.isFinite ? z.clamp(-1.0, 1.0).toDouble() : 0;
  }

  /// 轮盘的手指已经松开。
  void releasePointer() {
    _stickX = 0;
    _stickZ = 0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (phase != GulpPhase.playing && phase != GulpPhase.finale) {
      return;
    }
    final playing = phase == GulpPhase.playing;
    final aim = playing ? _aim : Offset.zero;
    final step = run.step(dt, aimX: aim.dx, aimZ: aim.dy, clock: playing);
    _spawnPops(step);
    for (final pop in pops) {
      pop.age += dt;
    }
    pops.removeWhere((pop) => pop.age >= GulpPop.life);
    final moment = _moments.take(step);
    _play(moment);
    _pulse(step);

    final previous = phase;
    if (step.won) {
      phase = GulpPhase.won;
      _commitBest();
    } else if (step.finale) {
      phase = GulpPhase.finale;
    }
    if (step.timedOut) {
      phase = GulpPhase.shortfall;
    }

    var emit = previous != phase;
    if (moment.callout != null) {
      callout = moment.callout;
      _calloutLeft = moment.seconds;
      emit = true;
    } else if (_calloutLeft > 0) {
      _calloutLeft -= dt;
      if (_calloutLeft <= 0) {
        callout = null;
        emit = true;
      }
    }
    final timeTick = (timeLeft * 10).floor();
    final sizeTick = (radius * 10).floor();
    if (emit || timeTick != _shownTime || sizeTick != _shownRadius) {
      _shownTime = timeTick;
      _shownRadius = sizeTick;
      _emit();
    }
  }

  /// 方向键和 WASD。相反的两边同时按下时抵消。
  ///
  /// 往上是大楼的方向。没有方向键时不消费事件。
  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    var x = 0.0;
    var z = 0.0;
    if (_held(
      keysPressed,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.keyA,
    )) {
      x -= 1;
    }
    if (_held(
      keysPressed,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.keyD,
    )) {
      x += 1;
    }
    if (_held(
      keysPressed,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.keyW,
    )) {
      z += 1;
    }
    if (_held(
      keysPressed,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.keyS,
    )) {
      z -= 1;
    }
    _keysX = x;
    _keysZ = z;
    if (x == 0 && z == 0) {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  void onDispose() {
    _disposed = true;
    super.onDispose();
  }

  Offset get _aim {
    if (_keysX != 0 || _keysZ != 0) {
      return Offset(_keysX, _keysZ);
    }
    return Offset(_stickX, _stickZ);
  }

  void _spawnPops(CityStep step) {
    for (final hit in step.swallowed) {
      if (hit.role == PropRole.tower) {
        continue;
      }
      CityProp? prop;
      for (final item in run.props) {
        if (item.id == hit.id) {
          prop = item;
          break;
        }
      }
      if (prop == null || prop.growth <= 0) {
        continue;
      }
      pops.add(
        GulpPop(x: prop.x, z: prop.z, label: '+${formatSize(prop.growth)}'),
      );
    }
  }

  void _play(GulpMoment moment) {
    final audio = _audio;
    if (audio == null) {
      return;
    }
    for (final sound in moment.sounds) {
      unawaited(audio.playSfx(sound));
    }
  }

  void _pulse(CityStep step) {
    final haptics = _haptics;
    if (haptics == null) {
      return;
    }
    final small = step.swallowed.where(
      (hit) => hit.role != PropRole.taxi && hit.role != PropRole.tower,
    );
    if (small.isNotEmpty) {
      haptics.light();
    }
    final heavy =
        step.finale ||
        step.won ||
        step.timedOut ||
        step.swallowed.any((hit) => hit.role == PropRole.taxi);
    if (heavy) {
      haptics.medium();
    }
  }

  void _commitBest() {
    final left = double.parse(timeLeft.toStringAsFixed(1));
    if (left <= best) {
      return;
    }
    best = left;
    final write = _progress?.write(_gameId, timeLeft.toStringAsFixed(1));
    if (write != null) {
      unawaited(write);
    }
  }

  bool _held(
    Set<LogicalKeyboardKey> keys,
    LogicalKeyboardKey first,
    LogicalKeyboardKey second,
  ) {
    return keys.contains(first) || keys.contains(second);
  }

  void _emit() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  static double _readBest(ProgressStore? progress, String gameId) {
    final raw = progress?.read(gameId);
    if (raw == null) {
      return 0;
    }
    return double.tryParse(raw) ?? 0;
  }
}

/// 吞下后从物件位置飘起的加数。
class GulpPop {
  /// [label] 像 `+3` 这样的短字。[x] 和 [z] 是地面坐标。
  GulpPop({required this.x, required this.z, required this.label});

  /// 地面横向位置。
  final double x;

  /// 地面纵深。
  final double z;

  /// 飘起的字。
  final String label;

  /// 已经显示了多少秒。
  double age = 0;

  /// 一共显示多久，秒。
  static const life = 0.75;
}
