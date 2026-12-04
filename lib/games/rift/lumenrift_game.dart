import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../theme/lumen_palette.dart';
import '../engine.dart';
import 'components/drift_shard.dart';
import 'components/lumen_core.dart';
import 'components/rift_backdrop.dart';

/// 一局「光隙」所处的阶段。
enum RunPhase {
  /// 标题遮罩。光核停在场地偏下，不生成碎片。
  title,

  /// 进行中。按节拍生成流萤和裂隙，并结算碰撞。
  playing,

  /// 生命耗尽。停止生成，等待重新开始。
  over,
}

/// 「光隙」的画面循环。
///
/// 玩家操纵 [core]。流萤加 1 分，裂隙扣 1 条命并进入短暂无敌。
/// 生命降到 0 时进入 [RunPhase.over]。
/// 分数、生命或阶段变化会 [notifyListeners]，供画面上的分数遮罩刷新。
///
/// 指针拖动使光核追向触点；方向键与 WASD 直接给出方向，并优先于指针。
class LumenriftGame extends FlameGame
    with KeyboardEvents, PanDetector, ChangeNotifier {
  LumenriftGame() {
    core = LumenCore();
  }

  final math.Random _random = math.Random();

  /// 玩家操纵的光核。在 [onLoad] 之前就已创建，便于遮罩和测试持有同一实例。
  late final LumenCore core;

  /// 当前阶段。初始为 [RunPhase.title]。
  RunPhase phase = RunPhase.title;

  /// 本局接住的流萤数量。
  int score = 0;

  /// 剩余光核。新局从 3 开始，被裂隙击中减 1。
  int lives = 3;

  double _moteIn = 0.6;
  double _riftIn = 1.5;
  bool _disposed = false;

  /// 画布清屏色，与壳的墨底一致。
  @override
  Color backgroundColor() => LumenPalette.ink;

  /// 画面原点在左上角。先放背景，再放光核。
  @override
  Future<void> onLoad() async {
    camera.viewfinder.anchor = Anchor.topLeft;
    world.add(RiftBackdrop()..priority = -20);
    world.add(core);
    _placeCore();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (phase == RunPhase.title) {
      _placeCore();
    }
  }

  /// 清零分数和生命，移除场上碎片，从 [RunPhase.playing] 重新开始。
  ///
  /// 第一枚流萤在约 0.45 秒后出现，第一道裂隙在约 1.4 秒后出现。
  void beginRun() {
    score = 0;
    lives = 3;
    phase = RunPhase.playing;
    _moteIn = 0.45;
    _riftIn = 1.4;
    core.invulnerableFor = 0;
    core.trackingPointer = false;
    core.keyboard.setValues(0, 0);
    for (final shard in world.children.whereType<DriftShard>().toList()) {
      shard.removeFromParent();
    }
    _placeCore();
    _emit();
  }

  /// 只在 [RunPhase.playing] 时生成碎片并结算碰撞。
  @override
  void update(double dt) {
    super.update(dt);
    if (phase != RunPhase.playing) {
      return;
    }

    _moteIn -= dt;
    _riftIn -= dt;
    if (_moteIn <= 0) {
      // 流萤固定大约 0.85 秒一枚。
      _moteIn = 0.85;
      _spawn(harmful: false);
    }
    if (_riftIn <= 0) {
      // 裂隙间隔从 1.55 秒起，每得 1 分缩短 0.02 秒，最快 0.72 秒。
      _riftIn = math.max(0.72, 1.55 - score * 0.02);
      _spawn(harmful: true);
    }
    _resolveHits();
  }

  @override
  void onPanStart(DragStartInfo info) {
    _aimAt(info.eventPosition.widget);
  }

  @override
  void onPanUpdate(DragUpdateInfo info) {
    _aimAt(info.eventPosition.widget);
  }

  /// 松手后光核停在当前位置，不再追向最后的触点。
  @override
  void onPanEnd(DragEndInfo info) {
    core.trackingPointer = false;
  }

  /// 手势被系统取消时与松手相同，停止指针跟踪。
  @override
  void onPanCancel() {
    core.trackingPointer = false;
  }

  /// 把方向键或 WASD 合成一个方向向量，写入 [LumenCore.keyboard]。
  ///
  /// 左右、上下可同时按下。没有任何方向键时不消费事件，交给外层。
  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    var x = 0.0;
    var y = 0.0;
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
      y -= 1;
    }
    if (_held(
      keysPressed,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.keyS,
    )) {
      y += 1;
    }
    core.keyboard.setValues(x, y);
    if (x == 0 && y == 0) {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  void onDispose() {
    _disposed = true;
    super.onDispose();
  }

  /// 进行中时让光核追向 [point]。[point] 使用画面坐标，原点在左上角。
  void _aimAt(Vector2 point) {
    if (phase != RunPhase.playing) {
      return;
    }
    core.trackingPointer = true;
    core.aim.setFrom(point);
  }

  bool _held(
    Set<LogicalKeyboardKey> keys,
    LogicalKeyboardKey first,
    LogicalKeyboardKey second,
  ) {
    return keys.contains(first) || keys.contains(second);
  }

  /// 把光核放到画面水平居中、略偏下的位置。尺寸尚未就绪时跳过。
  void _placeCore() {
    if (size.x <= 0 || size.y <= 0) {
      return;
    }
    core.position.setValues(size.x / 2, size.y * 0.62);
    core.aim.setFrom(core.position);
  }

  /// 在视野外生成一块碎片，并让它朝场地内侧飞。
  ///
  /// [harmful] 为真是裂隙，速度 120–210；否则是流萤，速度 70–120。
  /// 单位是逻辑像素/秒。
  void _spawn({required bool harmful}) {
    if (size.x <= 0 || size.y <= 0) {
      return;
    }
    final from = _edgePoint();
    final speed = harmful
        ? 120 + _random.nextDouble() * 90
        : 70 + _random.nextDouble() * 50;
    world.add(
      DriftShard(
        position: from,
        velocity: _towardField(from, speed),
        harmful: harmful,
      ),
    );
  }

  /// 在四边外侧 28 逻辑像素处取一个出生点，避免刚生成就贴在边界上。
  Vector2 _edgePoint() {
    final alongX = _random.nextDouble() * size.x;
    final alongY = _random.nextDouble() * size.y;
    return switch (_random.nextInt(4)) {
      0 => Vector2(alongX, -28),
      1 => Vector2(size.x + 28, alongY),
      2 => Vector2(alongX, size.y + 28),
      _ => Vector2(-28, alongY),
    };
  }

  /// 朝场地内侧 20%–80% 的随机点，以 [speed]（逻辑像素/秒）前进。
  Vector2 _towardField(Vector2 from, double speed) {
    final target = Vector2(
      size.x * (0.2 + _random.nextDouble() * 0.6),
      size.y * (0.2 + _random.nextDouble() * 0.6),
    );
    final direction = target - from;
    if (direction.length2 < 1) {
      direction.setValues(0, 1);
    }
    direction.normalize();
    return direction * speed;
  }

  /// 碎片中心进入两者半径之和时视为命中，并移除该碎片。
  ///
  /// 无敌期间裂隙不扣生命；流萤在无敌期间仍可接住。
  /// 生命降到 0 时结束本局，并清掉键盘与指针输入。
  void _resolveHits() {
    for (final shard in world.children.whereType<DriftShard>().toList()) {
      if (!shard.isMounted) {
        continue;
      }
      final reach = shard.radius + LumenCore.radius;
      if (shard.position.distanceTo(core.position) > reach) {
        continue;
      }
      if (shard.harmful && core.invulnerable) {
        continue;
      }

      shard.removeFromParent();
      if (shard.harmful) {
        lives -= 1;
        core.stun();
        if (lives <= 0) {
          phase = RunPhase.over;
          core.keyboard.setValues(0, 0);
          core.trackingPointer = false;
        }
      } else {
        score += 1;
      }
      _emit();
      if (phase != RunPhase.playing) {
        return;
      }
    }
  }

  /// 通知遮罩刷新。引擎已销毁时跳过，避免通知已卸载的监听者。
  void _emit() {
    if (!_disposed) {
      notifyListeners();
    }
  }
}
