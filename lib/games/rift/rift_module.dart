import 'package:flutter/widgets.dart';

import '../../platform/audio/audio_manifest.dart';
import '../engine.dart';
import '../game_mark.dart';
import '../game_module.dart';
import '../game_session.dart';
import '../game_taxonomy.dart';
import 'lumen_overlay.dart';
import 'lumenrift_game.dart';
import 'rift_theme.dart';

/// 「光隙」：接住流萤、躲开裂隙的一局。
///
/// 当前没有音频资源，[audio] 为空清单。局面也不读写进度。
class RiftModule implements GameModule {
  const RiftModule();

  @override
  String get id => 'rift';

  @override
  String get title => '光隙';

  @override
  String get summary => '穿过光隙，接住流萤，躲开裂隙。';

  @override
  GameMark get mark => GameMark.rift;

  /// 走位躲闪，奇幻场面。线稿平面，全年龄的国产休闲无尽局。
  @override
  GameClassification get classification => const GameClassification(
    play: PlayMechanic.action,
    setting: GameSetting.fantasy,
    age: AgeRating.everyone,
    presentation: GamePresentation.twoD,
    art: GameArt.line,
    scale: GameScale.casual,
    origin: GameOrigin.domestic,
    narrative: GameNarrative.endless,
  );

  /// 墨底舞台。不跟随应用的浅色或深色。
  @override
  GameStage get stage =>
      const GameStage(background: RiftTheme.canvas, foreground: RiftTheme.text);

  /// 空清单。预载阶段不会访问资源包。
  @override
  AudioManifest get audio => const AudioManifest();

  /// 返回一局「光隙」。[session] 预留给音频和进度，当前局面不使用。
  @override
  Widget build(BuildContext context, GameSession session) {
    return const RiftPlay();
  }
}

/// 「光隙」的一局：底层是 [LumenriftGame]，上层是分数和阶段遮罩。
///
/// 页面销毁时暂停引擎，避免路由离开后画面循环仍在更新。
class RiftPlay extends StatefulWidget {
  const RiftPlay({super.key});

  @override
  State<RiftPlay> createState() => _RiftPlayState();
}

class _RiftPlayState extends State<RiftPlay> {
  late final LumenriftGame _game = LumenriftGame();

  @override
  void dispose() {
    _game.pauseEngine();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: GameWidget(game: _game)),
        Positioned.fill(child: LumenOverlay(game: _game)),
      ],
    );
  }
}
