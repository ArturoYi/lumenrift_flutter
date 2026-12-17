import 'dart:math' as math;

/// 「下坠」的井和手感常数。单位是井内像素和秒。
///
/// 井宽固定 21 格，每格 30。画面按屏宽缩放这条井，
/// 所以三格缺口始终占井宽的 3/21。
///
/// 红线速度里的「每 20 分一档」对应原作按帧 `+0.01` 的永久加算。
/// 这里改成每秒像素，一档大约是一颗球的直径，手感才听得见。
abstract final class ShaftMetrics {
  /// 一排的格数。
  static const columns = 21;

  /// 一组的格数。缺口按整组挖。
  static const groupSize = 3;

  /// 一排分成的组数。
  static const groups = columns ~/ groupSize;

  /// 一格的边长。
  static const cell = 30.0;

  /// 井宽。左右墙就在这条宽度上。
  static const fieldWidth = cell * columns;

  /// 小球半径。
  static const ballRadius = 14.0;

  /// 一层砖的厚度。
  static const brickThickness = 22.0;

  /// 金币环的半径。金币坐在砖的上沿。
  static const coinRadius = 7.0;

  /// 取景高度里希望铺下的层数。层距不会小于能看清的厚度。
  static const floorsInView = 10;

  /// 重力，像素/秒²。
  static const gravity = 2200.0;

  /// 下落速度上限，避免一帧穿过一层砖。
  static const maxFallSpeed = 640.0;

  /// 左右移动速度，像素/秒。按下就是这个速度，没有倾斜比例。
  static const moveSpeed = 420.0;

  /// 单次积分的最长时间，秒。更长的帧会拆开。
  static const maxStep = 1 / 30;

  /// 小球深度超过井高的这个比例后，取景才向下走。
  static const cameraArm = 0.45;

  /// 取景希望小球落在井高的这个位置。大于一半，留在中线以下。
  static const ballAnchor = 0.70;

  /// 红线在深度为 0 时的速度，像素/秒。
  static const lineBaseSpeed = 48.0;

  /// 每深入 1 像素，红线每秒多走的距离。
  static const lineDepthGain = 0.06;

  /// 每凑满 [pointsPerTier] 分，红线永久加快的速度，像素/秒。
  static const lineTierSpeed = 22.0;

  /// 多少分升一档。
  static const pointsPerTier = 20;

  /// 升档时红线闪这么久，秒。
  static const tierFlash = 0.28;

  /// 开局这么久之内不警告。井口处球和红线本来就挨着。
  static const catchArm = 0.55;

  /// 红线离球不超过这么多层时，算作正在逼近。
  static const catchFloors = 1.35;

  /// 一层的纵向间距。
  ///
  /// 高屏大约正好 [floorsInView] 层。矮屏不会把砖压到比球还薄，
  /// 这时屏幕里的层数会少于 10。
  static double pitchFor(double viewHeight) {
    final fitted = viewHeight / floorsInView;
    final readable = brickThickness + ballRadius * 2 + 36;
    return math.max(fitted, readable);
  }
}
