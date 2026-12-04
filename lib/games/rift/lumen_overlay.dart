import 'package:material_ui/material_ui.dart';

import '../../theme/lumen_palette.dart';
import 'lumenrift_game.dart';

/// 叠在「光隙」画面上的界面：标题、局内分数和结算。
///
/// 跟随 [game] 的分数、生命和 [RunPhase] 重建。局内层不接收指针，
/// 拖动仍交给底层游戏。
class LumenOverlay extends StatelessWidget {
  const LumenOverlay({super.key, required this.game});

  /// 提供阶段、分数、生命，以及开始和重开。
  final LumenriftGame game;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) {
        return switch (game.phase) {
          RunPhase.title => _Veil(child: _Title(onStart: game.beginRun)),
          RunPhase.playing => _Hud(score: game.score, lives: game.lives),
          RunPhase.over => _Veil(
            child: _GameOver(score: game.score, onRestart: game.beginRun),
          ),
        };
      },
    );
  }
}

/// 半透明墨色遮罩，内容居中。用于标题和结算。
class _Veil extends StatelessWidget {
  const _Veil({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: LumenPalette.inkVeil,
      child: Center(
        child: Padding(padding: const EdgeInsets.all(32), child: child),
      ),
    );
  }
}

/// 开局标题、操作说明和进入按钮。
class _Title extends StatelessWidget {
  const _Title({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          '光隙',
          style: TextStyle(
            color: LumenPalette.parchment,
            fontSize: 40,
            fontWeight: FontWeight.w700,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          '穿过光隙，接住流萤，躲开裂隙。',
          textAlign: TextAlign.center,
          style: TextStyle(color: LumenPalette.mist, fontSize: 16, height: 1.4),
        ),
        const SizedBox(height: 8),
        const Text(
          '拖动，或使用方向键 / WASD',
          textAlign: TextAlign.center,
          style: TextStyle(color: LumenPalette.mist, fontSize: 13, height: 1.4),
        ),
        const SizedBox(height: 32),
        _AmberButton(label: '进入光隙', onPressed: onStart),
      ],
    );
  }
}

/// 局内分数与剩余光核。
///
/// 使用 [IgnorePointer]，拖动可以穿过这层到达游戏。
/// 光核用 3 个圆点表示，亮起的个数等于剩余生命。
class _Hud extends StatelessWidget {
  const _Hud({required this.score, required this.lives});

  final int score;
  final int lives;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(64, 16, 24, 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '流萤 $score',
                style: const TextStyle(
                  color: LumenPalette.parchment,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
              const Spacer(),
              Semantics(
                label: '光核 $lives',
                child: Row(
                  children: [
                    for (var i = 0; i < 3; i++)
                      Container(
                        width: 8,
                        height: 8,
                        margin: EdgeInsets.only(left: i == 0 ? 0 : 8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < lives
                              ? LumenPalette.amber
                              : LumenPalette.amber.withValues(alpha: 0.24),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 结算：本局流萤数，以及用同一入口再开一局。
class _GameOver extends StatelessWidget {
  const _GameOver({required this.score, required this.onRestart});

  final int score;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          '光隙闭合',
          style: TextStyle(
            color: LumenPalette.parchment,
            fontSize: 32,
            fontWeight: FontWeight.w700,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          '流萤 $score',
          style: const TextStyle(
            color: LumenPalette.amber,
            fontSize: 40,
            fontWeight: FontWeight.w700,
            height: 1,
          ),
        ),
        const SizedBox(height: 32),
        _AmberButton(label: '再入光隙', onPressed: onRestart),
      ],
    );
  }
}

/// 琥珀底主按钮，最小高度 48，便于触控。
class _AmberButton extends StatelessWidget {
  const _AmberButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: LumenPalette.amber,
        foregroundColor: LumenPalette.inkText,
        minimumSize: const Size(160, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
