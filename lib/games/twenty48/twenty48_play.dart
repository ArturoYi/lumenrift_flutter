import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../game_session.dart';
import 'rules/archive.dart';
import 'rules/gesture.dart';
import 'rules/match.dart';
import 'twenty48_board.dart';
import 'twenty48_theme.dart';

/// 一局 2048 的界面。
///
/// 键盘、滑动和方向键都进 [_go]。动画播放时只保留最后一次方向，
/// 动画结束后再走那一步。胜利或结束的遮罩打开时丢掉缓存，
/// 避免棋盘在遮罩下面又自己动一格。
/// 减弱动态效果时不播位移，规则仍然马上生效。
class Twenty48Play extends StatefulWidget {
  /// [session] 提供进度和触觉。[match] 只在测试里注入。
  const Twenty48Play({super.key, required this.session, this.match});

  /// 这一页的进度、触觉和退出。
  final GameSession session;

  /// 测试注入的局面。缺省时从进度恢复，没有存档就新开一局。
  final Twenty48Match? match;

  @override
  State<Twenty48Play> createState() => _Twenty48PlayState();
}

class _Twenty48PlayState extends State<Twenty48Play>
    with TickerProviderStateMixin {
  late final Twenty48Match _match;
  final FocusNode _focus = FocusNode();
  final SaveGate _gate = SaveGate();
  late final AnimationController _turn;
  late final AnimationController _shake;
  late final AnimationController _gain;

  MoveOutcome? _animating;
  Direction? _queued;
  Direction? _shakeDirection;
  int? _pointer;
  Offset? _origin;
  var _gainAmount = 0;
  var _help = false;
  var _reduced = false;
  var _fresh = false;
  var _disposed = false;

  @override
  void initState() {
    super.initState();
    _match = widget.match ?? _restored();
    _turn = AnimationController(vsync: this, duration: Twenty48Motion.turn)
      ..addStatusListener(_onTurn)
      ..addListener(_rebuild);
    _shake = AnimationController(vsync: this, duration: Twenty48Motion.shake)
      ..addListener(_rebuild);
    _gain = AnimationController(vsync: this, duration: Twenty48Motion.gain)
      ..addListener(_rebuild);
    if (widget.match == null && _fresh) {
      _write();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focus.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _write();
    _turn.dispose();
    _shake.dispose();
    _gain.dispose();
    _focus.dispose();
    super.dispose();
  }

  Twenty48Match _restored() {
    final loaded = decodeBoard(
      widget.session.progress.read(widget.session.gameId),
    );
    final match = loaded.match;
    if (match != null) {
      return match;
    }
    _fresh = true;
    return Twenty48Match(best: loaded.best);
  }

  bool get _showingWin => _match.won && !_match.winShown && _animating == null;

  bool get _showingOver => _match.over && !_showingWin && _animating == null;

  bool get _blocked => _showingWin || _showingOver;

  void _rebuild() {
    if (_disposed || !mounted) {
      return;
    }
    setState(() {});
  }

  void _onTurn(AnimationStatus status) {
    if (_disposed ||
        status != AnimationStatus.completed ||
        _animating == null) {
      return;
    }
    final outcome = _animating!;
    _animating = null;
    _finish(outcome);
    if (mounted) {
      setState(() {});
    }
  }

  /// 接收一个方向。动画进行中只覆盖缓存，不把按键排成队列。
  void _go(Direction direction) {
    if (!mounted || _help || _blocked) {
      return;
    }
    if (_animating != null) {
      _queued = direction;
      return;
    }
    final outcome = _match.move(direction);
    if (!outcome.moved) {
      widget.session.haptics.selection();
      _shakeDirection = direction;
      if (!_reduced) {
        _shake.forward(from: 0);
      }
      setState(() {});
      return;
    }
    if (outcome.gained > 0) {
      widget.session.haptics.light();
    }
    _persist(force: outcome.bestGrew || outcome.ended || outcome.reachedWin);
    if (outcome.gained > 0 && !_reduced) {
      _gainAmount = outcome.gained;
      _gain.forward(from: 0);
    } else {
      _gainAmount = 0;
    }
    if (_reduced) {
      _finish(outcome);
      setState(() {});
      return;
    }
    _turn.value = 0;
    _animating = outcome;
    setState(() {});
    _turn.forward();
  }

  void _finish(MoveOutcome outcome) {
    if (outcome.reachedWin || outcome.ended) {
      widget.session.haptics.medium();
      _queued = null;
      return;
    }
    final next = _queued;
    _queued = null;
    if (next == null) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _go(next);
      }
    });
  }

  void _undo() {
    if (_animating != null || _help || !_match.undo()) {
      return;
    }
    _queued = null;
    _gainAmount = 0;
    _persist(force: true);
    setState(() {});
  }

  void _restart() {
    _animating = null;
    _queued = null;
    _help = false;
    _gainAmount = 0;
    _turn.stop();
    _shake.stop();
    _gain.stop();
    _match.restart();
    _persist(force: true);
    setState(() {});
  }

  void _continue() {
    _match.acknowledgeWin();
    _persist(force: true);
    setState(() {});
  }

  void _openHelp() {
    if (_animating != null || _blocked) {
      return;
    }
    setState(() => _help = true);
  }

  void _persist({bool force = false}) {
    if (force) {
      _gate.reset();
      _write();
      return;
    }
    if (_gate.tick()) {
      _write();
    }
  }

  void _write() {
    unawaited(
      widget.session.progress.write(widget.session.gameId, encodeBoard(_match)),
    );
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    final direction = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft || LogicalKeyboardKey.keyA => Direction.left,
      LogicalKeyboardKey.arrowRight ||
      LogicalKeyboardKey.keyD => Direction.right,
      LogicalKeyboardKey.arrowUp || LogicalKeyboardKey.keyW => Direction.up,
      LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.keyS => Direction.down,
      _ => null,
    };
    if (direction == null) {
      return KeyEventResult.ignored;
    }
    _go(direction);
    return KeyEventResult.handled;
  }

  void _down(PointerDownEvent event) {
    if (_pointer != null) {
      return;
    }
    _pointer = event.pointer;
    _origin = event.localPosition;
  }

  void _up(PointerUpEvent event) {
    if (event.pointer != _pointer) {
      return;
    }
    final origin = _origin;
    _pointer = null;
    _origin = null;
    if (origin == null) {
      return;
    }
    final delta = event.localPosition - origin;
    final direction = directionOfSwipe(delta.dx, delta.dy);
    if (direction != null) {
      _go(direction);
    }
  }

  void _cancel(PointerEvent event) {
    if (event.pointer != _pointer) {
      return;
    }
    _pointer = null;
    _origin = null;
  }

  @override
  Widget build(BuildContext context) {
    _reduced = MediaQuery.disableAnimationsOf(context);
    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: ColoredBox(
        color: Twenty48Theme.page,
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final split = constraints.maxWidth > constraints.maxHeight;
                    if (split) {
                      return _landscape(constraints);
                    }
                    return _portrait(constraints);
                  },
                ),
              ),
              if (_help) _helpVeil(),
              if (_showingWin) _winVeil(),
              if (_showingOver) _overVeil(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _portrait(BoxConstraints constraints) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        children: [
          Padding(padding: const EdgeInsets.only(left: 48), child: _header()),
          const SizedBox(height: 16),
          Expanded(child: Center(child: _boardBox(constraints.maxWidth - 32))),
          const SizedBox(height: 16),
          _footer(),
          const SizedBox(height: 12),
          _pad(),
        ],
      ),
    );
  }

  Widget _landscape(BoxConstraints constraints) {
    final panel = math.min(280.0, math.max(200.0, constraints.maxWidth * 0.34));
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 48, 8, 16),
            child: Center(child: _boardBox(constraints.maxWidth - panel - 24)),
          ),
        ),
        SizedBox(
          width: panel,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(8, 48, 16, 16),
            child: Column(
              children: [
                _header(),
                const SizedBox(height: 16),
                _footer(),
                const SizedBox(height: 16),
                _pad(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _boardBox(double maxSide) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(
          500.0,
          math.min(
            maxSide,
            math.min(constraints.maxWidth, constraints.maxHeight),
          ),
        );
        final dx = _shakeDirection == null
            ? 0.0
            : shakeOffset(_shakeDirection!, _shake.value, horizontal: true);
        final dy = _shakeDirection == null
            ? 0.0
            : shakeOffset(_shakeDirection!, _shake.value, horizontal: false);
        return Transform.translate(
          offset: Offset(dx, dy),
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: _down,
            onPointerUp: _up,
            onPointerCancel: _cancel,
            child: Twenty48Board(
              key: const Key('twenty48-board'),
              side: side,
              tiles: _match.tiles,
              outcome: _animating,
              progress: _turn.value,
            ),
          ),
        );
      },
    );
  }

  Widget _header() {
    return Row(
      children: [
        const Expanded(
          child: FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: Text('2048', style: Twenty48Theme.title),
          ),
        ),
        const SizedBox(width: 8),
        _ScoreBox(
          label: '分数',
          value: _match.score,
          gain: _gainAmount,
          gainT: _gain.value,
        ),
        const SizedBox(width: 8),
        _ScoreBox(label: '最高分', value: _match.best),
      ],
    );
  }

  Widget _footer() {
    final undoLabel = '撤销(${_match.undosLeft})';
    return Row(
      children: [
        Expanded(child: _barButton('新游戏', _restart)),
        const SizedBox(width: 8),
        Expanded(
          child: _barButton(
            undoLabel,
            _match.canUndo && _animating == null ? _undo : null,
            key: const Key('twenty48-undo'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _barButton('玩法说明', _openHelp, key: const Key('twenty48-help')),
        ),
      ],
    );
  }

  Widget _barButton(String label, VoidCallback? onPressed, {Key? key}) {
    return FilledButton(
      key: key,
      style: Twenty48Theme.filled,
      onPressed: onPressed,
      child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1)),
    );
  }

  Widget _pad() {
    return const SizedBox(
      width: 160,
      child: Column(
        children: [
          _Arrow(Direction.up, Icons.keyboard_arrow_up, '向上'),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Arrow(Direction.left, Icons.keyboard_arrow_left, '向左'),
              _Arrow(Direction.down, Icons.keyboard_arrow_down, '向下'),
              _Arrow(Direction.right, Icons.keyboard_arrow_right, '向右'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _helpVeil() {
    return _Veil(
      reduced: _reduced,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('怎么玩', style: Twenty48Theme.headline),
          const SizedBox(height: 16),
          const Text(
            '向一个方向滑动，方块会靠到边上。\n'
            '相同数字撞在一起就合成两倍。\n'
            '每一块一轮只合成一次。\n'
            '每走一步，空位会出现新方块。\n'
            '撤销最多 3 次，只退回棋盘和步数。',
            textAlign: TextAlign.center,
            style: Twenty48Theme.body,
          ),
          const SizedBox(height: 24),
          FilledButton(
            style: Twenty48Theme.filled,
            onPressed: () => setState(() => _help = false),
            child: const Text('知道了'),
          ),
        ],
      ),
    );
  }

  Widget _winVeil() {
    return _Veil(
      reduced: _reduced,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('2048', style: Twenty48Theme.headline),
          const SizedBox(height: 12),
          const Text(
            '还可以继续，朝 4096 走。',
            textAlign: TextAlign.center,
            style: Twenty48Theme.body,
          ),
          const SizedBox(height: 24),
          FilledButton(
            key: const Key('twenty48-continue'),
            style: Twenty48Theme.filled,
            onPressed: _continue,
            child: const Text('继续挑战'),
          ),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('twenty48-overlay-new'),
            style: Twenty48Theme.filled,
            onPressed: _restart,
            child: const Text('新游戏'),
          ),
        ],
      ),
    );
  }

  Widget _overVeil() {
    return _Veil(
      reduced: _reduced,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('结束', style: Twenty48Theme.headline),
          const SizedBox(height: 16),
          Text('分数 ${_match.score}', style: Twenty48Theme.stat),
          Text('最高分 ${_match.best}', style: Twenty48Theme.stat),
          Text('步数 ${_match.moves}', style: Twenty48Theme.stat),
          Text('最大方块 ${_match.maxTile}', style: Twenty48Theme.stat),
          const SizedBox(height: 24),
          FilledButton(
            key: const Key('twenty48-overlay-new'),
            style: Twenty48Theme.filled,
            onPressed: _restart,
            child: const Text('新游戏'),
          ),
          if (_match.canUndo) ...[
            const SizedBox(height: 8),
            FilledButton(
              style: Twenty48Theme.filled,
              onPressed: _undo,
              child: Text('撤销(${_match.undosLeft})'),
            ),
          ],
        ],
      ),
    );
  }
}

/// 顶栏里的一格分数。
class _ScoreBox extends StatelessWidget {
  /// [gain] 大于 0 时，在数字上方飘一段 `+N`。
  const _ScoreBox({
    required this.label,
    required this.value,
    this.gain = 0,
    this.gainT = 0,
  });

  final String label;
  final int value;
  final int gain;
  final double gainT;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label $value',
      child: SizedBox(
        width: 76,
        height: 56,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            DecoratedBox(
              decoration: const BoxDecoration(
                color: Twenty48Theme.board,
                borderRadius: BorderRadius.all(Radius.circular(6)),
              ),
              child: SizedBox(
                width: 76,
                height: 56,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(label, style: Twenty48Theme.scoreLabel),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('$value', style: Twenty48Theme.score),
                    ),
                  ],
                ),
              ),
            ),
            if (gain > 0 && gainT < 1)
              Positioned(
                left: 0,
                right: 0,
                top: -18,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: (1 - gainT).clamp(0, 1),
                    child: Transform.translate(
                      offset: Offset(0, -16 * gainT),
                      child: Text(
                        '+$gain',
                        textAlign: TextAlign.center,
                        style: Twenty48Theme.gain,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 遮罩。淡入 200 毫秒，点在内容外不会把它关掉。
class _Veil extends StatelessWidget {
  const _Veil({required this.reduced, required this.child});

  final bool reduced;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: reduced ? Duration.zero : Twenty48Motion.veil,
          curve: Curves.easeOut,
          builder: (context, opacity, child) {
            return ColoredBox(
              color: Twenty48Theme.veil.withValues(alpha: 0.8 * opacity),
              child: Opacity(opacity: opacity, child: child),
            );
          },
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: Twenty48Theme.page,
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 一颗方向键。按下后交给外层的 [_Twenty48PlayState._go]。
class _Arrow extends StatelessWidget {
  const _Arrow(this.direction, this.icon, this.tooltip);

  final Direction direction;
  final IconData icon;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final state = context.findAncestorStateOfType<_Twenty48PlayState>();
    return IconButton(
      key: Key('twenty48-${direction.name}'),
      tooltip: tooltip,
      style: Twenty48Theme.arrow,
      onPressed: () => state?._go(direction),
      icon: Icon(icon),
    );
  }
}
