import 'package:flutter/widgets.dart';

import '../../theme/lumen_palette.dart';

/// 可按住的动作键。报告按下和抬起，本身不播放声音。
///
/// 按下调用 [onPressStart]。抬起先调用 [onPressEnd]，再调用 [onPressed]。
/// 手势取消只调用 [onPressEnd]，不触发 [onPressed]。
/// 三个回调都可以省略。[label] 既是按钮文字，也是无障碍标签。
class ActionButton extends StatelessWidget {
  const ActionButton({
    super.key,
    required this.label,
    this.onPressStart,
    this.onPressEnd,
    this.onPressed,
  });

  /// 按钮文字，同时作为无障碍标签。
  final String label;

  /// 手指按下时调用。
  final VoidCallback? onPressStart;

  /// 手指抬起或手势取消时调用。
  final VoidCallback? onPressEnd;

  /// 一次完整点击抬起时调用，发生在 [onPressEnd] 之后。
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTapDown: (_) => onPressStart?.call(),
        onTapUp: (_) {
          onPressEnd?.call();
          onPressed?.call();
        },
        onTapCancel: () => onPressEnd?.call(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: LumenPalette.amber,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: LumenPalette.inkText,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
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
