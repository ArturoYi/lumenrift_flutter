import 'package:material_ui/material_ui.dart';

import 'fall_moments.dart';
import 'fall_theme.dart';
import 'falldown_game.dart';

/// 叠在「下坠」上的界面：标题、局内金币和结算。
///
/// 跟随 [game] 的阶段、分数和深度重建。局内层不接收指针，
/// 拖动轮盘仍交给下面的游戏。
class FalldownOverlay extends StatelessWidget {
  /// [game] 提供阶段、分数、深度、档位、最佳，以及开始和重开。
  const FalldownOverlay({super.key, required this.game});

  final FalldownGame game;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) {
        return switch (game.phase) {
          FallPhase.title => _Veil(child: _Title(game: game)),
          FallPhase.playing => _Hud(game: game),
          FallPhase.over => _Veil(child: _GameOver(game: game)),
        };
      },
    );
  }
}

/// 遮罩铺满画面，内容居中。
class _Veil extends StatelessWidget {
  const _Veil({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: ColoredBox(
        color: FallTheme.veil,
        child: Center(
          child: Padding(padding: const EdgeInsets.all(32), child: child),
        ),
      ),
    );
  }
}

/// 开局标题、规则和进入按钮。已有记录时带上最佳。
class _Title extends StatelessWidget {
  const _Title({required this.game});

  final FalldownGame game;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('下坠', style: FallTheme.display),
        const SizedBox(height: 16),
        const Text(
          '往下掉。缺口永远是三格宽。\n每 20 枚金币，红线就永久加快。',
          textAlign: TextAlign.center,
          style: FallTheme.body,
        ),
        const SizedBox(height: 8),
        const Text(
          '触摸拖动摇杆，也可以用方向键',
          textAlign: TextAlign.center,
          style: FallTheme.hint,
        ),
        if (game.best > 0) ...[
          const SizedBox(height: 16),
          Text('最佳 ${game.best}', style: FallTheme.hint),
        ],
        const SizedBox(height: 32),
        _LineButton(label: '开始下坠', onPressed: game.beginRun),
      ],
    );
  }
}

/// 局内金币、深度、档位，以及要追的最佳。
///
/// 使用 [IgnorePointer]，按住可以穿过这层。左边留出返回键的位置。
/// 里程碑字幕停在分数下面、小球上面，不挡住缺口。
class _Hud extends StatelessWidget {
  const _Hud({required this.game});

  final FalldownGame game;

  @override
  Widget build(BuildContext context) {
    final callout = game.callout;
    return IgnorePointer(
      child: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(64, 16, 24, 16),
              child: Align(
                alignment: Alignment.topLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      label: '金币 ${game.score}',
                      child: Text('${game.score}', style: FallTheme.score),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '深度 ${game.depth} · 档位 ${game.tier}',
                      style: FallTheme.hint,
                    ),
                    if (game.best > 0) ...[
                      const SizedBox(height: 8),
                      Text(
                        game.brokeRecord ? '新纪录' : '最佳 ${game.best}',
                        style: game.brokeRecord
                            ? FallTheme.hint.copyWith(color: FallTheme.line)
                            : FallTheme.hint,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (callout != null)
            Align(
              alignment: const Alignment(0, -0.42),
              child: Semantics(
                liveRegion: true,
                child: Text(_stamp(callout), style: _stampStyle(callout)),
              ),
            ),
        ],
      ),
    );
  }
}

String _stamp(FallCallout callout) {
  return switch (callout) {
    FallCallout.level => '升档',
    FallCallout.record => '新纪录',
    FallCallout.closing => '红线逼近',
  };
}

TextStyle _stampStyle(FallCallout callout) {
  if (callout == FallCallout.level) {
    return FallTheme.headline;
  }
  return FallTheme.headline.copyWith(color: FallTheme.line);
}

/// 结算：本局金币、深度，以及记下的最佳。只能重开。
class _GameOver extends StatelessWidget {
  const _GameOver({required this.game});

  final FalldownGame game;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          game.brokeRecord ? '新纪录' : '红线追上了',
          style: game.brokeRecord
              ? FallTheme.headline.copyWith(color: FallTheme.line)
              : FallTheme.headline,
        ),
        const SizedBox(height: 16),
        Semantics(
          label: '金币 ${game.score}',
          child: Text('${game.score}', style: FallTheme.result),
        ),
        const SizedBox(height: 8),
        Text('深度 ${game.depth} · 档位 ${game.tier}', style: FallTheme.hint),
        if (game.best > 0) ...[
          const SizedBox(height: 8),
          Text('最佳 ${game.best}', style: FallTheme.hint),
        ],
        const SizedBox(height: 32),
        _LineButton(label: '再来一次', onPressed: game.beginRun),
      ],
    );
  }
}

/// 舞台上的绯红主按钮。样式来自 [FallTheme.button]。
class _LineButton extends StatelessWidget {
  const _LineButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: FallTheme.button,
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
