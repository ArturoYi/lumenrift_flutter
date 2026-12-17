import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// 触摸摇杆的尺寸和跟手计算。控件本身不带颜色。
///
/// 底座直径 128，旋钮 48，都落在 8 像素网格上。
/// 旋钮中心最多离开圆心 [travel]，再远就把圆心挪过去，让旋钮留在指尖下。
abstract final class TouchStick {
  /// 底座外径。
  static const diameter = 128.0;

  /// 旋钮直径。不小于 48，按住时看得清。
  static const knobDiameter = 48.0;

  /// 旋钮外缘和底座描边之间留出的空隙。
  static const inset = 8.0;

  /// 底座半径。
  static double get radius => diameter / 2;

  /// 旋钮中心能离开圆心的最远距离。
  static double get travel => radius - knobDiameter / 2 - inset;

  /// 触摸和手写笔显示摇杆。鼠标和触控板不显示。
  static bool showsFor(PointerDeviceKind kind) {
    return kind != PointerDeviceKind.mouse &&
        kind != PointerDeviceKind.trackpad;
  }

  /// 手指超出 [travel] 时，把圆心收到指尖内侧，使旋钮中心落在指尖上。
  ///
  /// 还在行程内、或者位移不是有限数时，圆心不动。
  static Offset anchor(Offset origin, Offset finger, double travel) {
    final delta = finger - origin;
    final distance = delta.distance;
    if (!distance.isFinite || distance == 0 || distance <= travel) {
      return origin;
    }
    return finger - delta * (travel / distance);
  }
}

/// 摇杆此刻画在哪里。移动时只通知画面，方向文字变了才通知无障碍。
class TouchStickHandle extends ChangeNotifier {
  /// 底座圆心，用叠层自己的坐标。
  Offset origin = Offset.zero;

  /// 旋钮中心相对 [origin] 的位移。
  Offset knob = Offset.zero;

  /// 正在显示。鼠标拖动时保持关闭。
  bool shown = false;

  /// 读屏用的方向。隐藏时为 `null`。
  final ValueNotifier<String?> semantics = ValueNotifier<String?>(null);

  /// 把底座和旋钮放到 [origin]、[knob]，读屏文字换成 [label]。
  void place({
    required Offset origin,
    required Offset knob,
    required String label,
  }) {
    this.origin = origin;
    this.knob = knob;
    shown = true;
    notifyListeners();
    if (semantics.value != label) {
      semantics.value = label;
    }
  }

  /// 收起摇杆。已经收起时不再通知。
  void hide() {
    if (!shown && semantics.value == null) {
      return;
    }
    shown = false;
    knob = Offset.zero;
    notifyListeners();
    semantics.value = null;
  }

  @override
  void dispose() {
    semantics.dispose();
    super.dispose();
  }
}

/// 叠在游戏上的摇杆。不接收指针。
///
/// [plate] 画成半透明底座，[knob] 画成更实的旋钮。
/// 拖动时只重建这块 128 像素的圆盘，方向没变就不刷新读屏节点。
class TouchStickView extends StatelessWidget {
  /// [handle] 提供圆心和旋钮。[semanticsKey] 供测试找到方向文字。
  const TouchStickView({
    super.key,
    required this.handle,
    required this.plate,
    required this.knob,
    required this.semanticsKey,
  });

  /// 当前这一帧的位置。
  final TouchStickHandle handle;

  /// 底座和十字，调用方传入不透明色，这里再降透明度。
  final Color plate;

  /// 旋钮颜色。
  final Color knob;

  /// 读屏节点的键。隐藏时树上没有这个键。
  final Key semanticsKey;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: _StickMotion(handle: handle, plate: plate, knob: knob),
          ),
          ValueListenableBuilder<String?>(
            valueListenable: handle.semantics,
            builder: (context, label, _) {
              if (label == null) {
                return const SizedBox.shrink();
              }
              return Semantics(
                key: semanticsKey,
                container: true,
                label: '方向',
                value: label,
                child: const SizedBox.expand(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StickMotion extends StatefulWidget {
  const _StickMotion({
    required this.handle,
    required this.plate,
    required this.knob,
  });

  final TouchStickHandle handle;
  final Color plate;
  final Color knob;

  @override
  State<_StickMotion> createState() => _StickMotionState();
}

class _StickMotionState extends State<_StickMotion> {
  @override
  void initState() {
    super.initState();
    widget.handle.addListener(_changed);
  }

  @override
  void didUpdateWidget(_StickMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.handle != widget.handle) {
      oldWidget.handle.removeListener(_changed);
      widget.handle.addListener(_changed);
    }
  }

  @override
  void dispose() {
    widget.handle.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final handle = widget.handle;
    if (!handle.shown) {
      return const SizedBox.shrink();
    }
    final radius = TouchStick.radius;
    return Stack(
      children: [
        Positioned(
          left: handle.origin.dx - radius,
          top: handle.origin.dy - radius,
          width: TouchStick.diameter,
          height: TouchStick.diameter,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _StickPainter(
                knob: handle.knob,
                plate: widget.plate,
                knobColor: widget.knob,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ],
    );
  }
}

class _StickPainter extends CustomPainter {
  _StickPainter({
    required this.knob,
    required Color plate,
    required Color knobColor,
  }) : _plate = Paint()..color = plate.withValues(alpha: 0.36),
       _ring = Paint()
         ..color = plate.withValues(alpha: 0.78)
         ..style = PaintingStyle.stroke
         ..strokeWidth = 2,
       _cross = Paint()
         ..color = plate.withValues(alpha: 0.48)
         ..strokeWidth = 2
         ..strokeCap = StrokeCap.round,
       _knob = Paint()..color = knobColor.withValues(alpha: 0.92),
       _knobEdge = Paint()
         ..color = knobColor.withValues(alpha: 1)
         ..style = PaintingStyle.stroke
         ..strokeWidth = 2;

  final Offset knob;
  final Paint _plate;
  final Paint _ring;
  final Paint _cross;
  final Paint _knob;
  final Paint _knobEdge;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 1;
    canvas.drawCircle(center, radius, _plate);
    final arm = radius - 16;
    canvas.drawLine(
      center.translate(-arm, 0),
      center.translate(arm, 0),
      _cross,
    );
    canvas.drawLine(
      center.translate(0, -arm),
      center.translate(0, arm),
      _cross,
    );
    canvas.drawCircle(center, radius, _ring);
    final cap = center + knob;
    final capRadius = TouchStick.knobDiameter / 2;
    canvas.drawCircle(cap, capRadius, _knob);
    canvas.drawCircle(cap, capRadius, _knobEdge);
  }

  @override
  bool shouldRepaint(covariant _StickPainter oldDelegate) {
    return oldDelegate.knob != knob ||
        oldDelegate._plate.color != _plate.color ||
        oldDelegate._knob.color != _knob.color;
  }
}
