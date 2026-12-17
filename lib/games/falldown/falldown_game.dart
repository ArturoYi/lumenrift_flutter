import 'dart:async';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../platform/audio/audio_bus.dart';
import '../../platform/haptics/haptics.dart';
import '../../platform/storage/progress_store.dart';
import '../engine.dart';
import 'components/shaft_view.dart';
import 'fall_moments.dart';
import 'fall_theme.dart';
import 'rules/shaft_metrics.dart';
import 'rules/shaft_run.dart';

/// 一局「下坠」所处的阶段。
enum FallPhase {
  /// 标题遮罩。井停在发球层，不积分。
  title,

  /// 进行中。
  playing,

  /// 红线已经越过小球。停在这一帧，只能重开。
  over,
}

/// 「下坠」的画面循环。
///
/// 楼层、碰撞和红线在 [run] 里积分。Flame 提供帧循环、键盘和摄像机，
/// 井宽被缩放到屏幕宽度。轮盘方向由外面的监听写入 [steer]。
/// 分数、深度、阶段或里程碑字幕变化时 [notifyListeners]，供遮罩刷新。
class FalldownGame extends FlameGame with KeyboardEvents, ChangeNotifier {
  /// [progress] 保存本局超过记录的金币数，文本就是十进制整数。
  /// [haptics] 在收下金币、升档、破纪录和被追上时各响一次。
  /// [audio] 播放金币、逼近、破纪录和结束。缺省时这一局静音。
  FalldownGame({
    ProgressStore? progress,
    this._haptics,
    this._audio,
    String gameId = 'falldown',
  }) : _progress = progress,
       _gameId = gameId,
       best = _readBest(progress, gameId);

  final ProgressStore? _progress;
  final Haptics? _haptics;
  final AudioScope? _audio;
  final String _gameId;
  final FallMoments _moments = FallMoments();
  final Vector2 _look = Vector2.zero();

  /// 本局的积分。遮罩和测试读这里的分数、深度和红线。
  final ShaftRun run = ShaftRun();

  /// 当前阶段。初始为 [FallPhase.title]。
  FallPhase phase = FallPhase.title;

  /// 这款游戏记下的最高金币数。还没有记录时是 0。
  ///
  /// 一局进行中保持开局时的值，结束时才写成这一局的分数。
  /// 破纪录比的是这个数，避免分数一涨就把「超过」冲掉。
  int best;

  /// 正在显示的里程碑字幕。没有时为 `null`。
  FallCallout? callout;

  int _stick = 0;
  double _calloutLeft = 0;
  int _keys = 0;
  int _shownScore = -1;
  int _shownDepth = -1;
  var _disposed = false;

  /// 本局金币。
  int get score => run.score;

  /// 已经落过的层数。
  int get depth => run.depth;

  /// 红线的永久档位。
  int get tier => run.tier;

  /// 这一局的金币已经超过开局时的 [best]。
  bool get brokeRecord => _moments.recordNoted;

  /// 画布清屏色。
  @override
  Color backgroundColor() => FallTheme.canvas;

  @override
  Future<void> onLoad() async {
    camera.viewfinder.anchor = Anchor.topLeft;
    world.add(ShaftView());
    _fit(size);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _fit(size);
  }

  /// 清掉这一局的下落，从发球层重新开始。
  ///
  /// 井高还是 0 时不开始，避免在布局完成前把层距锁成 0。
  void beginRun() {
    final height = _worldHeight();
    if (height <= 0) {
      return;
    }
    run.reset(viewHeight: height);
    phase = FallPhase.playing;
    _stick = 0;
    _moments.reset();
    callout = null;
    _calloutLeft = 0;
    _shownScore = -1;
    _shownDepth = -1;
    _syncCamera();
    _emit();
  }

  /// 轮盘给出的横向方向。负数为左，正数为右，0 表示死区内或已经松开。
  ///
  /// 非进行中时忽略。键盘方向仍然优先于轮盘。
  void steer(int direction) {
    if (phase != FallPhase.playing) {
      return;
    }
    if (direction < 0) {
      _stick = -1;
    } else if (direction > 0) {
      _stick = 1;
    } else {
      _stick = 0;
    }
  }

  /// 轮盘的手指已经松开。
  void releasePointer() {
    _stick = 0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (phase != FallPhase.playing) {
      _syncCamera();
      return;
    }
    final result = run.step(dt, inputX: _input);
    _syncCamera();
    final moment = _moments.take(
      coin: result.coin,
      tierUp: result.tierUp,
      caught: result.caught,
      score: score,
      best: best,
      lineClosing: run.closing,
      dt: dt,
    );
    _play(moment);
    if (result.coin) {
      _haptics?.light();
    }
    if (result.caught || moment.record) {
      _haptics?.medium();
    } else if (result.tierUp) {
      _haptics?.selection();
    }
    if (result.caught) {
      phase = FallPhase.over;
      _stick = 0;
      callout = null;
      _calloutLeft = 0;
      _commitBest();
      _emit();
      return;
    }
    var emit = false;
    final shown = moment.callout != null && _show(moment);
    if (shown) {
      emit = true;
    } else if (_calloutLeft > 0) {
      _calloutLeft -= dt;
      if (_calloutLeft <= 0) {
        callout = null;
        emit = true;
      }
    }
    if (emit ||
        result.coin ||
        result.tierUp ||
        score != _shownScore ||
        depth != _shownDepth) {
      _shownScore = score;
      _shownDepth = depth;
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

  int get _input {
    if (_keys != 0) {
      return _keys;
    }
    return _stick;
  }

  void _fit(Vector2 size) {
    if (size.x <= 0 || size.y <= 0) {
      return;
    }
    camera.viewfinder.anchor = Anchor.topLeft;
    camera.viewfinder.zoom = size.x / ShaftMetrics.fieldWidth;
    final height = _worldHeight();
    if (height <= 0) {
      return;
    }
    if (phase == FallPhase.title || run.viewHeight == 0) {
      run.reset(viewHeight: height);
    } else {
      run.adoptView(height);
    }
    _syncCamera();
  }

  double _worldHeight() {
    final zoom = camera.viewfinder.zoom;
    if (zoom <= 0 || !zoom.isFinite || size.y <= 0) {
      return 0;
    }
    return size.y / zoom;
  }

  void _syncCamera() {
    _look.x = 0;
    _look.y = run.cameraY;
    camera.viewfinder.position = _look;
  }

  void _play(FallMoment moment) {
    final audio = _audio;
    if (audio == null) {
      return;
    }
    for (final sound in moment.sounds) {
      unawaited(audio.playSfx(sound));
    }
  }

  /// 破纪录的字幕还在时，升档和逼近不把它盖掉。
  bool _show(FallMoment moment) {
    final next = moment.callout;
    if (next == null) {
      return false;
    }
    if (callout == FallCallout.record &&
        _calloutLeft > 0 &&
        next != FallCallout.record) {
      return false;
    }
    callout = next;
    _calloutLeft = moment.seconds;
    return true;
  }

  void _commitBest() {
    if (score <= best) {
      return;
    }
    best = score;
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
