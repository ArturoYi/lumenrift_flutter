import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../games/game_module.dart';
import '../../platform/audio/audio_bus.dart';
import '../../platform/haptics/haptics.dart';
import '../../platform/storage/progress_store.dart';
import '../app_providers.dart';

/// 游玩页加载到哪一步。
enum PlayStatus {
  /// 目录里没有这个 id。
  missing,

  /// 正在预载音频。
  loading,

  /// 可以挂上游戏组件。
  ready,
}

/// 一局游戏的页面状态。
class PlayModel {
  /// [status] 决定视图画缺失、加载还是游戏本身。
  const PlayModel({required this.status, this.module});

  /// 当前步骤。
  final PlayStatus status;

  /// 找到的游戏。缺失时为空。
  final GameModule? module;
}

/// 按游戏 id 持有的游玩页状态。离开路由后释放这次音频访问。
final playViewModelProvider = NotifierProvider.autoDispose
    .family<PlayViewModel, PlayModel, String>(PlayViewModel.new);

/// 游玩页的 ViewModel。
///
/// 按游戏 id 查找模块，打开它的 [AudioScope] 并预载清单。
/// 离开页面时释放这次访问，即使预载尚未完成。
class PlayViewModel extends Notifier<PlayModel> {
  /// [gameId] 用来区分不同游戏的状态。
  PlayViewModel(this.gameId);

  /// 要打开的游戏 id。
  final String gameId;

  AudioScope? _scope;

  @override
  PlayModel build() {
    final dependencies = ref.read(appDependenciesProvider);
    final module = dependencies.catalog.find(gameId);
    if (module == null) {
      return const PlayModel(status: PlayStatus.missing);
    }
    final scope = dependencies.audio.open(module.audio);
    _scope = scope;
    ref.onDispose(() {
      scope.dispose();
      if (identical(_scope, scope)) {
        _scope = null;
      }
    });
    scope.prepare().then((_) {
      if (!ref.mounted || !scope.active) {
        return;
      }
      state = PlayModel(status: PlayStatus.ready, module: module);
    });
    return PlayModel(status: PlayStatus.loading, module: module);
  }

  /// 这次访问的播放作用域。还没打开或已经释放时为空。
  AudioScope? get scope => _scope;

  /// 交给游戏的触觉入口。
  Haptics get haptics => ref.read(appDependenciesProvider).haptics;

  /// 交给游戏的进度存储。
  ProgressStore get progress => ref.read(appDependenciesProvider).progress;
}
