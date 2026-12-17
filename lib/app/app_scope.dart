import '../games/game_catalog.dart';
import '../platform/audio/audio_bus.dart';
import '../platform/haptics/haptics.dart';
import '../platform/storage/launch_store.dart';
import '../platform/storage/progress_store.dart';
import 'app_settings.dart';

/// 壳在整棵树上共享的依赖。
///
/// 由应用入口创建，经 [appDependenciesProvider] 下发。
/// 页面通过它取得设置、音频、触觉、进度、启动记录和目录，不自行构造存储或播放器。
class AppDependencies {
  /// 持有已经可用的设置、音频、触觉、进度、启动记录和目录。
  ///
  /// 调用方在应用退出时调用 [dispose]。
  AppDependencies({
    required this.settings,
    required this.audio,
    required this.haptics,
    required this.progress,
    required this.launch,
    required this.catalog,
  });

  /// 语言、静音和各路音量。变更会通知界面，并驱动 [audio] 调整当前播放。
  final AppSettings settings;

  /// 全应用唯一的播放入口。同一时间只保留一次游戏访问。
  final AudioBus audio;

  /// 全应用唯一的触觉入口。游戏按设置开关请求轻触、冲击或选择反馈。
  final Haptics haptics;

  /// 按游戏 id 存取进度文本。内容格式由各游戏自己决定。
  final ProgressStore progress;

  /// 是否首次启动。离开启动页时记下，之后一直为已经启动过。
  final LaunchStore launch;

  /// 已注册的游戏。目录页按此列表展示，游玩页按 id 查找。
  final GameCatalog catalog;

  /// 释放 [audio] 和 [settings] 上的监听。触觉、进度和启动记录没有需要关闭的资源。
  void dispose() {
    audio.dispose();
    settings.dispose();
  }
}
