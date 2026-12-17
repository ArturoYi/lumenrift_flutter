import 'package:flutter/widgets.dart';

import '../../kit/controls/touch_stick.dart';
import '../../platform/audio/audio_manifest.dart';
import '../engine.dart';
import '../game_mark.dart';
import '../game_module.dart';
import '../game_session.dart';
import '../game_taxonomy.dart';
import 'fall_moments.dart';
import 'fall_theme.dart';
import 'fall_stick.dart';
import 'falldown_game.dart';
import 'falldown_overlay.dart';

/// 「下坠」：穿过三格宽的缺口，在红线追上之前收下金币。
///
/// 四段音效对应收下金币、红线逼近、破纪录和被追上。
/// 升档没有单独的音效，整井地板会换成下一档明度。
/// 最高金币数写入进度。
class FalldownModule implements GameModule {
  /// 常用于目录注册。
  const FalldownModule();

  @override
  String get id => 'falldown';

  @override
  String get title => '下坠';

  @override
  String get summary => '穿过缺口往下掉，在红线追上之前收下金币。';

  @override
  GameMark get mark => GameMark.fall;

  /// 穿缺口躲线是动作。井和金币没有世界观，归在抽象。
  /// 扁平平面，全年龄的国产休闲无尽局。
  @override
  GameClassification get classification => const GameClassification(
    play: PlayMechanic.action,
    setting: GameSetting.abstract,
    age: AgeRating.everyone,
    presentation: GamePresentation.twoD,
    art: GameArt.flat,
    scale: GameScale.casual,
    origin: GameOrigin.domestic,
    narrative: GameNarrative.endless,
  );

  /// 绯红近黑的井。不跟随应用的浅色或深色。
  @override
  GameStage get stage =>
      const GameStage(background: FallTheme.canvas, foreground: FallTheme.text);

  /// 金币、逼近、结束、新纪录。路径相对于 `assets/`。
  @override
  AudioManifest get audio => const AudioManifest(
    sfx: {
      FallSfx.coin: 'games/falldown/audio/coin.wav',
      FallSfx.catchUp: 'games/falldown/audio/catch_up.wav',
      FallSfx.gameOver: 'games/falldown/audio/game_over.wav',
      FallSfx.newRecord: 'games/falldown/audio/new_record.wav',
    },
  );

  /// 返回一局「下坠」。[session] 提供音效、触觉和最高分。
  @override
  Widget build(BuildContext context, GameSession session) {
    return FalldownPlay(session: session);
  }
}

/// 「下坠」的一局：底层是 [FalldownGame]，上层是分数和阶段遮罩。
///
/// 触摸时在指尖放一个半透明摇杆，鼠标和触控板不画出来。
/// 只认第一根手指。旋钮跟着指尖，超出底座后圆心一起挪。
/// 横向偏移越过死区才推动小球，同一根手指滑回去就能换向。
/// 页面销毁时暂停引擎，避免离开路由后仍在积分。
class FalldownPlay extends StatefulWidget {
  /// [session] 在这一页有效。音效、进度和触觉从这里取出。
  const FalldownPlay({super.key, required this.session});

  final GameSession session;

  @override
  State<FalldownPlay> createState() => _FalldownPlayState();
}

class _FalldownPlayState extends State<FalldownPlay> {
  late final FalldownGame _game = FalldownGame(
    progress: widget.session.progress,
    haptics: widget.session.haptics,
    audio: widget.session.audio,
    gameId: widget.session.gameId,
  );
  final TouchStickHandle _stick = TouchStickHandle();
  Offset _origin = Offset.zero;
  int? _finger;
  var _showStick = false;

  @override
  void initState() {
    super.initState();
    _game.addListener(_onGame);
  }

  @override
  void dispose() {
    _game.removeListener(_onGame);
    _stick.dispose();
    _game.pauseEngine();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: _down,
            onPointerMove: _move,
            onPointerUp: _up,
            onPointerCancel: _up,
            child: GameWidget(game: _game),
          ),
        ),
        Positioned.fill(child: FalldownOverlay(game: _game)),
        Positioned.fill(
          child: TouchStickView(
            handle: _stick,
            plate: FallTheme.text,
            knob: FallTheme.ball,
            semanticsKey: const Key('fall-stick'),
          ),
        ),
      ],
    );
  }

  void _onGame() {
    if (_finger == null || _game.phase == FallPhase.playing) {
      return;
    }
    _clearStick();
  }

  void _down(PointerDownEvent event) {
    if (_finger != null || _game.phase != FallPhase.playing) {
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
    if (_game.phase != FallPhase.playing) {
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
    _origin = TouchStick.anchor(_origin, finger, FallStick.travel);
    final aim = FallStick.aim(finger - _origin);
    if (_showStick) {
      _stick.place(
        origin: _origin,
        knob: aim.knob,
        label: FallStick.label(aim.direction),
      );
    }
    _game.steer(aim.direction);
  }

  void _clearStick() {
    _finger = null;
    _showStick = false;
    _stick.hide();
    _game.releasePointer();
  }
}
