import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../kit/controls/touch_stick.dart';
import '../../platform/audio/audio_manifest.dart';
import '../game_mark.dart';
import '../game_module.dart';
import '../game_session.dart';
import '../game_taxonomy.dart';
import 'gulp_city.dart';
import 'gulp_game.dart';
import 'gulp_moments.dart';
import 'gulp_overlay.dart';
import 'gulp_stick.dart';
import 'gulp_theme.dart';

/// 「吞咽之城」：把洞开到能吞下摩天大楼。
///
/// 六段音效对应吞噬、晃动、出租车、大楼倾倒、胜利和超时。
/// 胜利时写下剩余秒数，只保留更早吞完的那一局。
class GulpModule implements GameModule {
  /// 常用于目录注册。
  const GulpModule();

  @override
  String get id => 'gulp';

  @override
  String get title => '吞咽之城';

  @override
  String get summary => '拖动洞口，吞下比它小的东西，在倒计时结束前吞掉摩天大楼。';

  @override
  GameMark get mark => GameMark.gulp;

  /// 走位吞东西是动作。玩具城是当代城市的缩影。
  /// 透视三维，全年龄的国产休闲一局。
  @override
  GameClassification get classification => const GameClassification(
    play: PlayMechanic.action,
    setting: GameSetting.urban,
    age: AgeRating.everyone,
    presentation: GamePresentation.threeD,
    art: GameArt.flat,
    scale: GameScale.casual,
    origin: GameOrigin.domestic,
    narrative: GameNarrative.linear,
  );

  /// 草地绿的舞台。返回键用深色，盖在亮草地上还看得清。
  /// 不跟随应用的浅色或深色。
  @override
  GameStage get stage =>
      const GameStage(background: GulpTheme.canvas, foreground: GulpTheme.ink);

  /// 吞噬、晃动、出租车、大楼、胜利、超时。路径相对于 `assets/`。
  @override
  AudioManifest get audio => const AudioManifest(
    sfx: {
      GulpSfx.swallow: 'games/gulp/audio/swallow.wav',
      GulpSfx.wobble: 'games/gulp/audio/wobble.wav',
      GulpSfx.taxi: 'games/gulp/audio/taxi.wav',
      GulpSfx.tower: 'games/gulp/audio/tower.wav',
      GulpSfx.win: 'games/gulp/audio/win.wav',
      GulpSfx.timeout: 'games/gulp/audio/timeout.wav',
    },
  );

  /// 返回一局「吞咽之城」。[session] 提供音效、触觉和最佳剩余时间。
  @override
  Widget build(BuildContext context, GameSession session) {
    return GulpPlay(session: session);
  }
}

/// 「吞咽之城」的一局：底层是三维城区，上层是倒计时和阶段遮罩。
///
/// 触摸时在指尖放一个半透明摇杆，鼠标和触控板不画出来。
/// 只认第一根手指。旋钮跟着指尖，超出底座后圆心一起挪。
/// 死区内洞不动，拉得越远洞越快。计时器推动规则，方向键不依赖焦点。
class GulpPlay extends StatefulWidget {
  /// [session] 在这一页有效。音效、进度和触觉从这里取出。
  const GulpPlay({super.key, required this.session});

  final GameSession session;

  @override
  State<GulpPlay> createState() => _GulpPlayState();
}

class _GulpPlayState extends State<GulpPlay>
    with SingleTickerProviderStateMixin {
  late final GulpGame _game = GulpGame(
    progress: widget.session.progress,
    haptics: widget.session.haptics,
    audio: widget.session.audio,
    gameId: widget.session.gameId,
  );
  final TouchStickHandle _stick = TouchStickHandle();
  Offset _origin = Offset.zero;
  var _showStick = false;
  late final Ticker _ticker = createTicker(_onTick);
  Duration? _lastTick;
  int? _finger;

  @override
  void initState() {
    super.initState();
    _game.addListener(_onGame);
    HardwareKeyboard.instance.addHandler(_onKey);
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    HardwareKeyboard.instance.removeHandler(_onKey);
    _game.removeListener(_onGame);
    _stick.dispose();
    _game.pauseEngine();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: GulpTheme.canvas)),
        Positioned.fill(
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: _down,
            onPointerMove: _move,
            onPointerUp: _up,
            onPointerCancel: _up,
            child: KeyedSubtree(
              key: const Key('gulp-city'),
              child: GulpCityView(game: _game),
            ),
          ),
        ),
        Positioned.fill(child: GulpOverlay(game: _game)),
        Positioned.fill(
          child: TouchStickView(
            handle: _stick,
            plate: GulpTheme.ink,
            knob: GulpTheme.hudText,
            semanticsKey: const Key('gulp-stick'),
          ),
        ),
        Positioned.fill(child: GulpPopLayer(game: _game)),
      ],
    );
  }

  void _onTick(Duration elapsed) {
    final last = _lastTick;
    _lastTick = elapsed;
    if (last == null) {
      return;
    }
    var dt = (elapsed - last).inMicroseconds / 1e6;
    if (!dt.isFinite || dt <= 0) {
      return;
    }
    if (dt > 0.05) {
      dt = 0.05;
    }
    _game.update(dt);
    if (mounted && _game.pops.isNotEmpty) {
      setState(() {});
    }
  }

  bool _onKey(KeyEvent event) {
    final keys = Set<LogicalKeyboardKey>.of(
      HardwareKeyboard.instance.logicalKeysPressed,
    );
    if (event is KeyDownEvent) {
      keys.add(event.logicalKey);
    } else if (event is KeyUpEvent) {
      keys.remove(event.logicalKey);
    }
    return _game.onKeyEvent(event, keys) == KeyEventResult.handled;
  }

  void _onGame() {
    if (_finger == null || _game.phase == GulpPhase.playing) {
      return;
    }
    _clearStick();
  }

  void _down(PointerDownEvent event) {
    if (_finger != null || _game.phase != GulpPhase.playing) {
      return;
    }
    _finger = event.pointer;
    _showStick = TouchStick.showsFor(event.kind);
    _origin = event.localPosition;
    _apply(event.localPosition);
  }

  void _move(PointerMoveEvent event) {
    if (event.pointer != _finger) {
      return;
    }
    if (_game.phase != GulpPhase.playing) {
      _clearStick();
      return;
    }
    _apply(event.localPosition);
  }

  void _up(PointerEvent event) {
    if (event.pointer != _finger) {
      return;
    }
    _clearStick();
  }

  void _apply(Offset finger) {
    _origin = TouchStick.anchor(_origin, finger, GulpStick.travel);
    final aim = GulpStick.aim(finger - _origin);
    if (_showStick) {
      _stick.place(
        origin: _origin,
        knob: aim.knob,
        label: GulpStick.label(aim.direction),
      );
    }
    final world = GulpStick.worldAim(aim.direction);
    _game.steer(world.dx, world.dy);
  }

  void _clearStick() {
    _finger = null;
    _showStick = false;
    _stick.hide();
    _game.releasePointer();
  }
}
