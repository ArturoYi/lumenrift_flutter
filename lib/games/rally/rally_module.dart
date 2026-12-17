import 'package:flutter/widgets.dart';

import '../../platform/audio/audio_manifest.dart';
import '../engine.dart';
import '../game_mark.dart';
import '../game_module.dart';
import '../game_session.dart';
import '../game_taxonomy.dart';
import 'rally_game.dart';
import 'rally_overlay.dart';
import 'rally_theme.dart';
import 'rules/court_projection.dart';
import 'rules/court_metrics.dart';

/// 「对拉」：把车拖到落点，把球打过网。
///
/// 当前没有音频资源，[audio] 为空清单。
/// 最长回合写入进度。
class RallyModule implements GameModule {
  /// 常用于目录注册。
  const RallyModule();

  @override
  String get id => 'rally';

  @override
  String get title => '对拉';

  @override
  String get summary => '把车拖到落点，把球打过网。';

  @override
  GameMark get mark => GameMark.rally;

  /// 把球打过网，按运动规则来回，归在体育。
  /// 球场没有城市生活的设定，题材记为抽象。
  /// 扁平平面，全年龄的国产休闲无尽局。
  @override
  GameClassification get classification => const GameClassification(
    play: PlayMechanic.sports,
    setting: GameSetting.abstract,
    age: AgeRating.everyone,
    presentation: GamePresentation.twoD,
    art: GameArt.flat,
    scale: GameScale.casual,
    origin: GameOrigin.domestic,
    narrative: GameNarrative.endless,
  );

  /// 陶土近黑的球场。不跟随应用的浅色或深色。
  @override
  GameStage get stage => const GameStage(
    background: RallyTheme.canvas,
    foreground: RallyTheme.text,
  );

  /// 空清单。预载阶段不会访问资源包。
  @override
  AudioManifest get audio => const AudioManifest();

  /// 返回一局「对拉」。[session] 提供触觉和最长回合。
  @override
  Widget build(BuildContext context, GameSession session) {
    return RallyPlay(session: session);
  }
}

/// 「对拉」的一局：底层是 [RallyGame]，上层是拍面、深度和阶段遮罩。
///
/// 拖拽把手指的横向位置反算到玩家所在的深度。
/// 页面销毁时暂停引擎，避免离开路由后仍在积分。
class RallyPlay extends StatefulWidget {
  /// [session] 在这一页有效。进度和触觉从这里取出。
  const RallyPlay({super.key, required this.session});

  final GameSession session;

  @override
  State<RallyPlay> createState() => _RallyPlayState();
}

class _RallyPlayState extends State<RallyPlay> {
  late final RallyGame _game = RallyGame(
    progress: widget.session.progress,
    haptics: widget.session.haptics,
    gameId: widget.session.gameId,
  );

  @override
  void dispose() {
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
            onPointerDown: _place,
            onPointerMove: _place,
            child: GameWidget(game: _game),
          ),
        ),
        Positioned.fill(child: RallyOverlay(game: _game)),
      ],
    );
  }

  void _place(PointerEvent event) {
    final box = context.findRenderObject();
    if (box is! RenderBox || box.size.width <= 0) {
      return;
    }
    _game.place(
      CourtProjection.unprojectX(
        screenX: event.localPosition.dx,
        z: CourtMetrics.playerZ,
        viewWidth: box.size.width,
      ),
    );
  }
}
