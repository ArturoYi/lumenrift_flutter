import 'dart:async';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../platform/haptics/haptics.dart';
import '../../platform/storage/progress_store.dart';
import '../engine.dart';
import 'components/court_view.dart';
import 'rally_theme.dart';
import 'rules/court_metrics.dart';
import 'rules/rally_run.dart';
import 'rules/shot_depth.dart';

/// 一局「对拉」所处的阶段。
enum RallyPhase {
  /// 标题遮罩。球还停在对手手上。
  title,

  /// 进行中。
  playing,

  /// 这一局已经分出胜负。
  over,
}

/// 「对拉」的画面循环。
///
/// 球、落点和计分在 [run] 里。Flame 提供帧循环和键盘。
/// 拖拽得到的横向位置由外面调用 [place]。方向键优先于拖拽。
/// 阶段、深度或拍面变化时 [notifyListeners]，供遮罩刷新。
class RallyGame extends FlameGame with KeyboardEvents, ChangeNotifier {
  /// [progress] 保存本局超过记录的回合数，文本就是十进制整数。
  /// [haptics] 在落地、击球和切换深度时各响一次。
  RallyGame({ProgressStore? progress, this._haptics, String gameId = 'rally'})
    : _progress = progress,
      _gameId = gameId,
      best = _readBest(progress, gameId);

  final ProgressStore? _progress;
  final Haptics? _haptics;
  final String _gameId;

  /// 本局的规则。遮罩和测试读这里的比分和球。
  final RallyRun run = RallyRun();

  /// 当前阶段。初始为 [RallyPhase.title]。
  RallyPhase phase = RallyPhase.title;

  /// 这款游戏记下的最长回合。还没有记录时是 0。
  int best;

  int _keys = 0;
  var _disposed = false;

  /// 画布清屏色。
  @override
  Color backgroundColor() => RallyTheme.canvas;

  @override
  Future<void> onLoad() async {
    camera.viewfinder.anchor = Anchor.topLeft;
    world.add(CourtView());
  }

  /// 从对手发球重新开始这一局。
  void beginRun() {
    run.begin();
    phase = RallyPhase.playing;
    _keys = 0;
    _emit();
  }

  /// 把玩家放到拖拽反算出来的横向位置。方向键按住时忽略。
  void place(double x) {
    if (phase != RallyPhase.playing || _keys != 0) {
      return;
    }
    run.place(x);
  }

  /// 选择这一拍的落点远近。非进行中时忽略。
  void setDepth(ShotDepth depth) {
    if (phase != RallyPhase.playing || run.depth == depth) {
      return;
    }
    run.depth = depth;
    _haptics?.selection();
    _emit();
  }

  /// 设置拍面角度，并限制在关闭和打开之间。
  void setAngle(double angle) {
    if (phase != RallyPhase.playing) {
      return;
    }
    final next = angle
        .clamp(CourtMetrics.angleMin, CourtMetrics.angleMax)
        .toDouble();
    if (next == run.angle) {
      return;
    }
    run.angle = next;
    _emit();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (phase != RallyPhase.playing) {
      return;
    }
    if (_keys != 0) {
      run.place(run.playerX + _keys * CourtMetrics.moveSpeed * dt);
    }
    final moment = run.step(dt);
    if (moment.bounced || moment.opponentHit) {
      _haptics?.light();
    }
    if (moment.playerHit) {
      _haptics?.medium();
    }
    if (moment.game) {
      phase = RallyPhase.over;
      _keys = 0;
      _commit();
      _emit();
    }
  }

  /// 左右方向键和 A / D。两边同时按下时抵消。
  ///
  /// 没有左右键时不消费事件。
  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    var x = 0;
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
    _keys = x;
    if (x == 0) {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  void onDispose() {
    _disposed = true;
    super.onDispose();
  }

  void _commit() {
    if (run.longest <= best) {
      return;
    }
    best = run.longest;
    final write = _progress?.write(_gameId, '$best');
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

  static int _readBest(ProgressStore? progress, String gameId) {
    final raw = progress?.read(gameId);
    if (raw == null) {
      return 0;
    }
    return int.tryParse(raw) ?? 0;
  }
}
