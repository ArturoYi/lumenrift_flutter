import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lumenrift_flutter/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../games/game_module.dart';
import '../../games/game_session.dart';
import '../lumen_theme.dart';
import 'play_view_model.dart';

/// 游玩页的视图。
///
/// 加载和缺失跟随应用主题。游戏进行时铺该游戏自己的舞台，不随浅色变亮。
class PlayView extends ConsumerWidget {
  /// [gameId] 对应 [playViewModelProvider] 里的那一局。
  const PlayView({super.key, required this.gameId});

  /// 要打开的游戏 id。
  final String gameId;

  /// 返回上一页。导航栈已经到底时留在当前页。
  void _exit(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final model = ref.watch(playViewModelProvider(gameId));
    final vm = ref.read(playViewModelProvider(gameId).notifier);
    final module = model.module;
    final scope = vm.scope;
    final Widget body;
    final GameStage? stage;
    if (model.status == PlayStatus.missing || module == null) {
      stage = null;
      body = _Message(l10n.playMissing);
    } else if (model.status != PlayStatus.ready || scope == null) {
      stage = null;
      body = _Message(l10n.playLoading);
    } else {
      stage = module.stage;
      body = module.build(
        context,
        GameSession(
          gameId: module.id,
          audio: scope,
          haptics: vm.haptics,
          progress: vm.progress,
          exit: () => _exit(context),
        ),
      );
    }

    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Scaffold(
      backgroundColor: stage?.background,
      body: Stack(
        children: [
          Positioned.fill(child: body),
          Positioned(
            left: 8,
            top: 8,
            child: SafeArea(
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                color: stage?.foreground ?? onSurface,
                onPressed: () => _exit(context),
                icon: const Icon(Icons.arrow_back),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 加载中或找不到游戏时居中显示的一句说明。
class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: LumenText.of(context).title,
        ),
      ),
    );
  }
}
