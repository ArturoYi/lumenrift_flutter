import 'package:flutter/widgets.dart';

import '../../platform/audio/audio_manifest.dart';
import '../game_mark.dart';
import '../game_module.dart';
import '../game_session.dart';
import '../game_taxonomy.dart';
import 'twenty48_play.dart';
import 'twenty48_theme.dart';

/// 「2048」：滑动合并，拼出 2048。
///
/// 没有音效。最高分和当前局面写在进度里，撤销栈不写。
class Twenty48Module implements GameModule {
  /// 常用于目录注册。
  const Twenty48Module();

  @override
  String get id => 'twenty48';

  @override
  String get title => '2048';

  @override
  String get summary => '滑动合并数字，拼出 2048。';

  @override
  GameMark get mark => GameMark.tiles;

  /// 滑动合并是解谜。没有世界观，归在抽象。
  /// 规则来自公开的数字合并，这一版仍是合集里的国产休闲小游戏。
  /// 扁平平面，全年龄，一局合并到底。
  @override
  GameClassification get classification => const GameClassification(
    play: PlayMechanic.puzzle,
    setting: GameSetting.abstract,
    age: AgeRating.everyone,
    presentation: GamePresentation.twoD,
    art: GameArt.flat,
    scale: GameScale.casual,
    origin: GameOrigin.domestic,
    narrative: GameNarrative.endless,
  );

  /// 暖纸色舞台。不跟随应用的浅色或深色。
  @override
  GameStage get stage => const GameStage(
    background: Twenty48Theme.page,
    foreground: Twenty48Theme.ink,
  );

  /// 空清单。这一局不播声音。
  @override
  AudioManifest get audio => const AudioManifest();

  /// 返回一局 2048。[session] 提供进度和触觉。
  @override
  Widget build(BuildContext context, GameSession session) {
    return Twenty48Play(session: session);
  }
}
