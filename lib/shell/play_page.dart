import 'package:lumenrift_flutter/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_scope.dart';
import '../games/game_module.dart';
import '../games/game_session.dart';
import '../platform/audio/audio_bus.dart';
import '../theme/lumen_palette.dart';

/// 一局游戏的页面。
///
/// 按 [gameId] 查找模块，打开它的 [AudioScope] 并预载清单。
/// 预载完成前显示加载文案；目录中没有该 id 时显示缺失文案。
/// 离开页面时释放这次访问，即使预载尚未完成。
/// 加载和缺失跟随当前主题。游戏本身画在墨色画布上，不随浅色主题变亮。
class PlayPage extends StatefulWidget {
  const PlayPage({super.key, required this.gameId});

  /// 路由 `/play/:gameId` 中的游戏 id。
  final String gameId;

  @override
  State<PlayPage> createState() => _PlayPageState();
}

class _PlayPageState extends State<PlayPage> {
  GameModule? _module;
  AudioScope? _scope;

  /// 依赖只解析一次。后续 [didChangeDependencies] 不再重复打开音频。
  var _started = false;

  /// 清单中的资源已经尝试预载，可以挂上游戏组件。
  var _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    final deps = AppScope.of(context);
    final module = deps.catalog.find(widget.gameId);
    _module = module;
    if (module == null) {
      return;
    }
    final scope = deps.audio.open(module.audio);
    _scope = scope;
    scope.prepare().then((_) {
      if (!mounted || !scope.active) {
        return;
      }
      setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _scope?.dispose();
    super.dispose();
  }

  /// 返回上一页。导航栈已经到底时留在当前页。
  void _exit() {
    if (context.canPop()) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final module = _module;
    final scope = _scope;
    final Widget body;
    if (module == null) {
      body = _Message(l10n.playMissing);
    } else if (!_ready || scope == null) {
      body = _Message(l10n.playLoading);
    } else {
      final deps = AppScope.of(context);
      body = module.build(
        context,
        GameSession(
          gameId: module.id,
          audio: scope,
          haptics: deps.haptics,
          progress: deps.progress,
          exit: _exit,
        ),
      );
    }

    final playing = module != null && _ready && scope != null;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Scaffold(
      backgroundColor: playing ? LumenPalette.ink : null,
      body: Stack(
        children: [
          Positioned.fill(child: body),
          Positioned(
            left: 8,
            top: 8,
            child: SafeArea(
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                color: playing ? LumenPalette.parchment : onSurface,
                onPressed: _exit,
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
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
