import 'package:material_ui/material_ui.dart';

import 'gulp_game.dart';
import 'gulp_moments.dart';
import 'gulp_theme.dart';

/// 叠在「吞咽之城」上的界面：标题、倒计时、终局和两种结算。
///
/// 跟随 [game] 的阶段、剩余时间和洞半径重建。
/// 局内层不接收指针，拖动仍交给下面的游戏。
class GulpOverlay extends StatelessWidget {
  /// [game] 提供阶段、半径、剩余时间和开始。
  const GulpOverlay({super.key, required this.game});

  final GulpGame game;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) {
        return switch (game.phase) {
          GulpPhase.title => _Veil(child: _Title(game: game)),
          GulpPhase.playing || GulpPhase.finale => _Hud(game: game),
          GulpPhase.won => _Veil(child: _Won(game: game)),
          GulpPhase.shortfall => _Veil(child: _Shortfall(game: game)),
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
        color: GulpTheme.veil,
        child: Center(
          child: Padding(padding: const EdgeInsets.all(32), child: child),
        ),
      ),
    );
  }
}

/// 开局标题、规则和进入按钮。已有记录时带上最佳剩余时间。
class _Title extends StatelessWidget {
  const _Title({required this.game});

  final GulpGame game;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('吞咽之城', style: GulpTheme.display),
        const SizedBox(height: 16),
        const Text(
          '比洞口小的东西会从边缘翻进去，洞会变大。\n太大的只会在边缘晃。倒计时结束前吞下摩天大楼。',
          textAlign: TextAlign.center,
          style: GulpTheme.body,
        ),
        const SizedBox(height: 8),
        const Text(
          '触摸拖动摇杆改变方向，也可以用方向键',
          textAlign: TextAlign.center,
          style: GulpTheme.hint,
        ),
        if (game.best > 0) ...[
          const SizedBox(height: 16),
          Text('最佳剩余 ${formatSeconds(game.best)} 秒', style: GulpTheme.hint),
        ],
        const SizedBox(height: 32),
        _AccentButton(label: '开始吞噬', onPressed: game.beginRun),
      ],
    );
  }
}

/// 局内尺寸、倒计时和大楼进度。终局沿用这一层，时间已经停住。
///
/// 使用 [IgnorePointer]，按住可以穿过这层。左边留出返回键的位置。
class _Hud extends StatelessWidget {
  const _Hud({required this.game});

  final GulpGame game;

  @override
  Widget build(BuildContext context) {
    final callout = game.callout;
    return IgnorePointer(
      child: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(56, 8, 16, 0),
              child: Align(
                alignment: Alignment.topLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _Pill(
                      '尺寸 ${formatSize(game.radius)}',
                      id: const Key('gulp-size'),
                    ),
                    const SizedBox(height: 8),
                    _Pill('大楼 ${game.towerPercent}%'),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _Pill(
                  formatClock(game.timeLeft),
                  id: const Key('gulp-time'),
                  semantics: '剩余 ${formatSeconds(game.timeLeft)} 秒',
                ),
              ),
            ),
          ),
          if (callout != null)
            Align(
              alignment: const Alignment(0, -0.18),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  _stamp(callout),
                  textAlign: TextAlign.center,
                  style: GulpTheme.shout,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

String _stamp(GulpCallout callout) {
  return switch (callout) {
    GulpCallout.taxiWobble => '太大了！',
    GulpCallout.taxi => '太大了！\n现在够了！',
    GulpCallout.tower => '摩天大楼',
    GulpCallout.win => '倒进去了',
    GulpCallout.shortfall => '时间到',
  };
}

/// 深色圆角徽章。
class _Pill extends StatelessWidget {
  const _Pill(this.label, {this.id, this.semantics});

  final String label;
  final Key? id;
  final String? semantics;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: GulpTheme.hud,
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Semantics(
          label: semantics,
          child: Text(label, key: id, style: GulpTheme.pill),
        ),
      ),
    );
  }
}

/// 胜利：大楼在倒计时结束前倒完。
class _Won extends StatelessWidget {
  const _Won({required this.game});

  final GulpGame game;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('大楼倒进去了', style: GulpTheme.headline),
        const SizedBox(height: 16),
        Semantics(
          label: '剩余 ${formatSeconds(game.timeLeft)} 秒',
          child: Text(
            '剩余 ${formatSeconds(game.timeLeft)} 秒',
            style: GulpTheme.result,
          ),
        ),
        if (game.best > 0) ...[
          const SizedBox(height: 8),
          Text('最佳剩余 ${formatSeconds(game.best)} 秒', style: GulpTheme.hint),
        ],
        const SizedBox(height: 32),
        _AccentButton(label: '再来一次', onPressed: game.beginRun),
      ],
    );
  }
}

/// 险些失败：时间耗尽，仍写出当前洞口和大楼所需的尺寸。
class _Shortfall extends StatelessWidget {
  const _Shortfall({required this.game});

  final GulpGame game;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('时间到', style: GulpTheme.headline),
        const SizedBox(height: 16),
        Text(
          '洞口 ${formatSize(game.radius)}',
          key: const Key('gulp-size'),
          style: GulpTheme.result,
        ),
        const SizedBox(height: 8),
        Text(
          '摩天大楼需要 ${formatSize(game.requiredRadius)}',
          key: const Key('gulp-need'),
          style: GulpTheme.body,
        ),
        const SizedBox(height: 8),
        Text('还差 ${formatSize(game.gap)}', style: GulpTheme.hint),
        const SizedBox(height: 32),
        _AccentButton(label: '再来一次', onPressed: game.beginRun),
      ],
    );
  }
}

/// 舞台上的琥珀主按钮。样式来自 [GulpTheme.button]。
class _AccentButton extends StatelessWidget {
  const _AccentButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: GulpTheme.button,
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
