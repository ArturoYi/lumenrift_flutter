import 'package:flutter/widgets.dart';

import '../platform/audio/audio_manifest.dart';
import 'game_mark.dart';
import 'game_session.dart';
import 'game_taxonomy.dart';

/// 一款游戏进行中的舞台。只有一套，不跟随应用的浅色或深色。
///
/// 游玩页用 [background] 铺底，返回键用 [foreground]。
/// 游戏内部的其它颜色由该游戏自己定义。
@immutable
class GameStage {
  /// 舞台底色 [background]，其上的返回键颜色 [foreground]。
  const GameStage({required this.background, required this.foreground});

  /// 铺满游玩页的底色。
  final Color background;

  /// 返回键在舞台上的颜色。
  final Color foreground;
}

/// 合集中的一款游戏。
///
/// 壳只依赖本接口。需要逐帧画面时，游戏在自己的目录导入
/// `package:lumenrift_flutter/games/engine.dart`，并从 [build] 返回该组件。
abstract interface class GameModule {
  /// 稳定标识，用于路由 `/play/:gameId` 和进度键。合集内必须唯一。
  String get id;

  /// 目录卡片上的名称。
  String get title;

  /// 目录卡片上的一句简介。长按格子时出现。
  String get summary;

  /// 目录格子上的单色标志。
  GameMark get mark;

  /// 玩法、题材、分级、呈现和规模。玩法是主分类。
  GameClassification get classification;

  /// 进行中的舞台。只有一套，不跟随应用明暗。
  GameStage get stage;

  /// 进入游戏前要预载的音频。没有资源时返回空清单。
  AudioManifest get audio;

  /// 构建这一局的界面。
  ///
  /// [session] 只在当前游玩页有效，页面销毁后其中的 [GameSession.audio] 失效。
  Widget build(BuildContext context, GameSession session);
}
