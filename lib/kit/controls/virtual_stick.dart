import 'package:flutter/widgets.dart';

/// 方向圆盘。把拖动变成 -1 到 1 的向量，本身不播放声音。
///
/// 手指相对圆心的位移会先限制在半径内。位移短于 [deadZone]
/// （相对半径的比例）时，旋钮回到圆心并回调 [Offset.zero]。
/// 松手和手势取消同样归零。[label] 只提供给无障碍语义，不画在圆盘上。
/// [plate]、[stroke] 和 [knob] 由使用它的游戏传入，控件本身不带颜色。
class VirtualStick extends StatefulWidget {
  const VirtualStick({
    super.key,
    required this.label,
    required this.onChanged,
    required this.plate,
    required this.stroke,
    required this.knob,
    this.diameter = 128,
    this.deadZone = 0.12,
  });

  /// 无障碍标签。
  final String label;

  /// 圆盘底色。
  final Color plate;

  /// 圆盘描边。
  final Color stroke;

  /// 旋钮颜色。
  final Color knob;

  /// 当前方向。分量在 -1 到 1，右和下为正。归零表示没有方向。
  final ValueChanged<Offset> onChanged;

  /// 圆盘外径，逻辑像素。默认 128。
  final double diameter;

  /// 死区，相对半径的比例。默认 0.12。小于该比例的拖动视为没有方向。
  final double deadZone;

  @override
  State<VirtualStick> createState() => _VirtualStickState();
}

class _VirtualStickState extends State<VirtualStick> {
  Offset _knob = Offset.zero;

  void _report(Offset local, {required bool released}) {
    if (released) {
      setState(() => _knob = Offset.zero);
      widget.onChanged(Offset.zero);
      return;
    }

    final radius = widget.diameter / 2;
    var delta = local - Offset(radius, radius);
    final distance = delta.distance;
    if (distance > radius && distance > 0) {
      delta = delta / distance * radius;
    }
    var scale = distance == 0 ? 0.0 : (delta.distance / radius);
    if (scale < widget.deadZone) {
      scale = 0;
      delta = Offset.zero;
    }
    final vector = radius == 0 || scale == 0
        ? Offset.zero
        : Offset(delta.dx / radius, delta.dy / radius);
    setState(() => _knob = delta);
    widget.onChanged(vector);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: (details) =>
            _report(details.localPosition, released: false),
        onPanUpdate: (details) =>
            _report(details.localPosition, released: false),
        onPanEnd: (_) => _report(Offset.zero, released: true),
        onPanCancel: () => _report(Offset.zero, released: true),
        child: SizedBox(
          width: widget.diameter,
          height: widget.diameter,
          child: Stack(
            alignment: Alignment.center,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.plate,
                  border: Border.all(color: widget.stroke, width: 2),
                ),
                child: SizedBox.square(dimension: widget.diameter),
              ),
              Transform.translate(
                offset: _knob,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.knob,
                  ),
                  child: const SizedBox.square(dimension: 48),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
