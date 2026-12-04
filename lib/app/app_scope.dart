import 'package:flutter/widgets.dart';

import '../games/game_catalog.dart';
import '../platform/audio/audio_bus.dart';
import '../platform/haptics/haptics.dart';
import '../platform/storage/progress_store.dart';
import 'app_settings.dart';

/// 壳在整棵树上共享的依赖。
///
/// 由应用入口创建，经 [AppScope] 下发。页面和游戏通过 [AppScope.of] 取得，
/// 不自行构造存储或播放器。
class AppDependencies {
  /// 持有已经可用的设置、音频、触觉、进度和目录。
  ///
  /// 调用方在应用退出时调用 [dispose]。
  AppDependencies({
    required this.settings,
    required this.audio,
    required this.haptics,
    required this.progress,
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

  /// 已注册的游戏。目录页按此列表展示，游玩页按 id 查找。
  final GameCatalog catalog;

  /// 释放 [audio] 和 [settings] 上的监听。触觉和进度存储没有需要关闭的资源。
  void dispose() {
    audio.dispose();
    settings.dispose();
  }
}

/// 把 [AppDependencies] 放到 widget 树中，供子树用 [of] 读取。
///
/// 挂在应用根组件的 `builder` 里，因此位于路由页面之上、本地化之下。
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.dependencies, required super.child});

  /// 当前进程的那一组依赖。运行期不会替换实例。
  final AppDependencies dependencies;

  /// 读取上方最近的 [AppScope]。
  ///
  /// 树中没有 [AppScope] 时，调试模式断言失败。
  static AppDependencies of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this widget');
    return scope!.dependencies;
  }

  /// 依赖实例被替换时通知子树。正常启动后这组对象保持不变。
  @override
  bool updateShouldNotify(AppScope oldWidget) {
    return dependencies != oldWidget.dependencies;
  }
}
