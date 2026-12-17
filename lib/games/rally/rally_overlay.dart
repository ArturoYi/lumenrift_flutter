import 'package:material_ui/material_ui.dart';

import 'rally_game.dart';
import 'rally_theme.dart';
import 'rules/court_metrics.dart';
import 'rules/shot_depth.dart';

/// 叠在「对拉」上的界面：标题、拍面、深度和结算。
///
/// 局内只有底栏接收指针，拖动可以穿过上面的空白到达球场。
class RallyOverlay extends StatelessWidget {
  /// [game] 提供阶段、深度和拍面，以及开始和重开。
  const RallyOverlay({super.key, required this.game});

  final RallyGame game;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) {
        return switch (game.phase) {
          RallyPhase.title => _Veil(child: _Title(game: game)),
          RallyPhase.playing => _Controls(game: game),
          RallyPhase.over => _Veil(child: _GameOver(game: game)),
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
        color: RallyTheme.veil,
        child: Center(
          child: Padding(padding: const EdgeInsets.all(32), child: child),
        ),
      ),
    );
  }
}

/// 开局标题、规则和进入按钮。已有记录时带上最长回合。
class _Title extends StatelessWidget {
  const _Title({required this.game});

  final RallyGame game;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('对拉', style: RallyTheme.display),
        const SizedBox(height: 16),
        const Text(
          '把车拖到落点。甜区把球打得更快。',
          textAlign: TextAlign.center,
          style: RallyTheme.body,
        ),
        const SizedBox(height: 8),
        const Text(
          '拖动左右移动，也可以用方向键',
          textAlign: TextAlign.center,
          style: RallyTheme.hint,
        ),
        if (game.best > 0) ...[
          const SizedBox(height: 16),
          Text('最佳 ${game.best}', style: RallyTheme.hint),
        ],
        const SizedBox(height: 32),
        _ClayButton(label: '开始对拉', onPressed: game.beginRun),
      ],
    );
  }
}

/// 拍面和深度。上面的空白不接收指针。
class _Controls extends StatelessWidget {
  const _Controls({required this.game});

  final RallyGame game;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Expanded(child: IgnorePointer(child: SizedBox.expand())),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _Angle(game: game),
                const SizedBox(width: 16),
                Expanded(child: _Depths(game: game)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 竖直的拍面角度。上方是关闭，下方是打开。
class _Angle extends StatelessWidget {
  const _Angle({required this.game});

  final RallyGame game;

  @override
  Widget build(BuildContext context) {
    final rounded = game.run.angle.round();
    final sign = rounded > 0 ? '+' : '';
    return SizedBox(
      width: 64,
      height: 160,
      child: Column(
        children: [
          const Text('关', style: RallyTheme.hint),
          Expanded(
            child: RotatedBox(
              quarterTurns: 3,
              child: SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: RallyTheme.dome,
                  inactiveTrackColor: RallyTheme.chip,
                  thumbColor: RallyTheme.line,
                  overlayColor: RallyTheme.dome.withValues(alpha: 0.16),
                  trackHeight: 4,
                ),
                child: Slider(
                  min: CourtMetrics.angleMin,
                  max: CourtMetrics.angleMax,
                  value: game.run.angle,
                  onChanged: game.setAngle,
                ),
              ),
            ),
          ),
          Text('$sign$rounded°', style: RallyTheme.hint),
          const Text('开', style: RallyTheme.hint),
        ],
      ),
    );
  }
}

/// Drop、Mid、Deep 三个落点。
class _Depths extends StatelessWidget {
  const _Depths({required this.game});

  final RallyGame game;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final depth in ShotDepth.values) ...[
          if (depth != ShotDepth.drop) const SizedBox(width: 8),
          Expanded(
            child: _DepthButton(game: game, depth: depth),
          ),
        ],
      ],
    );
  }
}

class _DepthButton extends StatelessWidget {
  const _DepthButton({required this.game, required this.depth});

  final RallyGame game;
  final ShotDepth depth;

  @override
  Widget build(BuildContext context) {
    final selected = game.run.depth == depth;
    final label = switch (depth) {
      ShotDepth.drop => 'Drop',
      ShotDepth.mid => 'Mid',
      ShotDepth.deep => 'Deep',
    };
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: () => game.setDepth(depth),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected ? RallyTheme.dome : RallyTheme.chip,
            borderRadius: const BorderRadius.all(Radius.circular(8)),
          ),
          child: SizedBox(
            height: 48,
            child: Center(
              child: Text(
                label,
                style: RallyTheme.chipText.copyWith(
                  color: selected ? RallyTheme.onDome : RallyTheme.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 结算：谁赢了这一局，以及记下的最长回合。只能重开。
class _GameOver extends StatelessWidget {
  const _GameOver({required this.game});

  final RallyGame game;

  @override
  Widget build(BuildContext context) {
    final won = game.run.score.playerWon;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(won ? '这一局赢了' : '这一局输了', style: RallyTheme.headline),
        const SizedBox(height: 16),
        Text('${game.run.longest}', style: RallyTheme.result),
        const SizedBox(height: 8),
        const Text('最长回合', style: RallyTheme.hint),
        if (game.best > 0) ...[
          const SizedBox(height: 8),
          Text('最佳 ${game.best}', style: RallyTheme.hint),
        ],
        const SizedBox(height: 32),
        _ClayButton(label: '再来一局', onPressed: game.beginRun),
      ],
    );
  }
}

/// 舞台上的陶土主按钮。样式来自 [RallyTheme.button]。
class _ClayButton extends StatelessWidget {
  const _ClayButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: RallyTheme.button,
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
