import 'package:flutter/widgets.dart';

import '../platform/audio/audio_manifest.dart';
import 'game_session.dart';

/// 合集中的一款游戏。
///
/// 壳只依赖本接口。需要逐帧画面时，游戏在自己的目录导入
/// `package:lumenrift_flutter/games/engine.dart`，并从 [build] 返回该组件。
abstract interface class GameModule {
  /// 稳定标识，用于路由 `/play/:gameId` 和进度键。合集内必须唯一。
  String get id;

  /// 目录卡片上的名称。
  String get title;

  /// 目录卡片上的一句简介。
  String get summary;

  /// 进入游戏前要预载的音频。没有资源时返回空清单。
  AudioManifest get audio;

  /// 构建这一局的界面。
  ///
  /// [session] 只在当前游玩页有效，页面销毁后其中的 [GameSession.audio] 失效。
  Widget build(BuildContext context, GameSession session);
}
