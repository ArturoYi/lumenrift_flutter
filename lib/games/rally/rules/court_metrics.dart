import 'shot_depth.dart';

/// 「对拉」的球场和手感常数。长度单位是球场单位，时间是秒。
///
/// 原点在近端底线中点。横向向右为正，纵深向对手为正，高度向上为正。
/// 玩家的车锁在 [playerZ]，只改横向。
abstract final class CourtMetrics {
  /// 球场宽。
  static const width = 8.0;

  /// 半宽。边线在这条距离上。
  static const halfWidth = width / 2;

  /// 球场长。近端是 0，远端是这个值。
  static const length = 18.0;

  /// 网所在的纵深。
  static const netZ = 9.0;

  /// 网高。低于这个高度过网，这一分算下网。
  static const netHeight = 0.9;

  /// 玩家击球平面。
  static const playerZ = 1.6;

  /// 对手击球平面。
  static const opponentZ = 16.5;

  /// 重力。
  static const gravity = 16.0;

  /// 落地后竖直速度保留的比例。
  static const restitution = 0.66;

  /// 甜区高度。接触高度靠近它就是 CRITICAL。
  static const sweetHeight = 0.8;

  /// 甜区上下范围。
  static const criticalBand = 0.16;

  /// 还能算击中的最低高度。
  static const hitMin = 0.28;

  /// 还能算击中的最高高度。
  static const hitMax = 1.7;

  /// 车和球在横向上算击中的距离。
  static const reach = 1.35;

  /// 拍面默认角度。正数是关闭拍面。
  static const angleDefault = 8.0;

  /// 拍面最小角度。打开拍面，弧线更高更慢。
  static const angleMin = -30.0;

  /// 拍面最大角度。关闭拍面，弧线更平更快。
  static const angleMax = 30.0;

  /// 发球的飞行时间。
  static const serveFlight = 1.15;

  /// 发球的第一落点纵深。
  static const serveBounceZ = 3.2;

  /// 发球出手高度。
  static const serveY = 1.2;

  /// 对手横向移动速度。
  static const opponentSpeed = 9.0;

  /// 方向键移动玩家的速度。
  static const moveSpeed = 5.5;

  /// 一分结束后、下一发球前的停顿。
  static const pointGap = 0.85;

  /// 相机在近端底线之后。
  static const cameraZ = -3.0;

  /// 相机高度。
  static const cameraY = 2.6;

  /// 横向透视强度，相对画面宽度。
  static const lateral = 0.483;

  /// 纵向透视强度，相对画面高度。
  static const vertical = 1.043;

  /// 地平线在画面高度中的位置。
  static const horizon = 0.091;

  /// 关闭拍面缩短飞行时间，打开拍面拉长。+30° 约为 0.72 倍，−30° 约为 1.28 倍。
  static double flightFor(ShotDepth depth, double angle) {
    final tilt = 1 - (angle / angleMax) * 0.28;
    return depth.flight * tilt;
  }
}
