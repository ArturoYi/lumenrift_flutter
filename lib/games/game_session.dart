import 'package:flutter/widgets.dart';

import '../platform/audio/audio_bus.dart';
import '../platform/haptics/haptics.dart';
import '../platform/storage/progress_store.dart';

/// 壳交给一局游戏的上下文。
///
/// 由游玩页创建。游戏用它播放音频、请求震动、读写进度和退出；
/// 播放器、触觉与存储的生命周期仍由壳管理。
class GameSession {
  const GameSession({
    required this.gameId,
    required this.audio,
    required this.haptics,
    required this.progress,
    required this.exit,
  });

  /// 当前模块 id，与路由参数和进度键一致。
  final String gameId;

  /// 本次访问的播放作用域。页面销毁后失效，迟到的播放会被丢弃。
  final AudioScope audio;

  /// 全合集共享的触觉入口。震动关闭或不支持的设备上，调用没有反馈。
  final Haptics haptics;

  /// 全合集共享的进度存储。读写时传入 [gameId]，避免和其他游戏混用。
  final ProgressStore progress;

  /// 退出本局并返回上一页。已在导航栈底时不会弹出。
  final VoidCallback exit;
}
