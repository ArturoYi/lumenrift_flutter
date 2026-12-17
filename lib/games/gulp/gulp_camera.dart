import 'dart:math' as math;
import 'dart:ui';

import 'rules/city_metrics.dart';
import 'rules/city_plan.dart';
import 'rules/city_run.dart';

/// 高角度透视镜头，以及物件朝洞口翻倒的转轴。
///
/// 坐标仍用城区单位。场景里再统一缩小。
/// 投影和透视相机同一套：右方向是世界上方向叉乘视线。
final class GulpShot {
  /// 垂直视野。
  static const fovRadiansY = 48 * math.pi / 180;

  /// 镜头抬起的角度，从水平面量起。太大就只看得到洞边。
  static const elevation = 46 * math.pi / 180;

  /// 洞心在画面上的高度。0 在顶，1 在底。
  static const holeAnchor = 0.74;

  /// 按洞的位置和半径取一帧。
  ///
  /// 洞的屏幕宽度约占短边的 [CityMetrics.holeShare]，并落在画面偏下。
  static GulpShot frame({
    required double holeX,
    required double holeZ,
    required double radius,
    required Size viewport,
  }) {
    final width = math.max(viewport.width, 1.0);
    final height = math.max(viewport.height, 1.0);
    final short = math.min(width, height);
    final safeRadius = math.max(radius, 1.0);
    final tanHalf = math.tan(fovRadiansY / 2);
    final share = CityMetrics.holeShare.clamp(0.05, 0.8);
    var distance = height * safeRadius / (share * short * tanHalf);
    final minDistance = safeRadius / math.sin(elevation) * 1.8;
    if (distance < minDistance) {
      distance = minDistance;
    }

    final sinE = math.sin(elevation);
    final cosE = math.cos(elevation);
    final size = Size(width, height);
    var low = 0.0;
    var high = distance * sinE;
    for (var step = 0; step < 18; step++) {
      final lookY = (low + high) / 2;
      final trial = GulpShot._compose(
        holeX: holeX,
        holeZ: holeZ,
        distance: distance,
        sinE: sinE,
        cosE: cosE,
        lookY: lookY,
      );
      final point = trial.project(holeX, 0, holeZ, size);
      if (point != null && point.dy > holeAnchor * height) {
        high = lookY;
      } else {
        low = lookY;
      }
    }
    return GulpShot._compose(
      holeX: holeX,
      holeZ: holeZ,
      distance: distance,
      sinE: sinE,
      cosE: cosE,
      lookY: (low + high) / 2,
    );
  }

  GulpShot._compose({
    required double distance,
    required double sinE,
    required double cosE,
    required double holeX,
    required double holeZ,
    required double lookY,
  }) : eyeX = holeX,
       eyeY = distance * sinE,
       eyeZ = holeZ - distance * cosE,
       targetX = holeX,
       targetY = lookY,
       targetZ = holeZ;

  /// 眼睛的横向位置。
  final double eyeX;

  /// 眼睛离地高度。
  final double eyeY;

  /// 眼睛的纵深。
  final double eyeZ;

  /// 注视点横向位置。
  final double targetX;

  /// 注视点高度。
  final double targetY;

  /// 注视点纵深。
  final double targetZ;

  /// 把城区里的一点投到屏幕。在镜头后面时返回 `null`。
  Offset? project(double x, double y, double z, Size viewport) {
    final fx = targetX - eyeX;
    final fy = targetY - eyeY;
    final fz = targetZ - eyeZ;
    final length = math.sqrt(fx * fx + fy * fy + fz * fz);
    if (length < 1e-8 || viewport.width <= 0 || viewport.height <= 0) {
      return null;
    }
    final fvx = fx / length;
    final fvy = fy / length;
    final fvz = fz / length;
    var rx = fvz;
    var ry = 0.0;
    var rz = -fvx;
    final rightLength = math.sqrt(rx * rx + ry * ry + rz * rz);
    if (rightLength < 1e-8) {
      return null;
    }
    rx /= rightLength;
    ry /= rightLength;
    rz /= rightLength;
    final ux = fvy * rz - fvz * ry;
    final uy = fvz * rx - fvx * rz;
    final uz = fvx * ry - fvy * rx;
    final dx = x - eyeX;
    final dy = y - eyeY;
    final dz = z - eyeZ;
    final camX = dx * rx + dy * ry + dz * rz;
    final camY = dx * ux + dy * uy + dz * uz;
    final camZ = dx * fvx + dy * fvy + dz * fvz;
    if (camZ <= 0.05) {
      return null;
    }
    final aspect = viewport.width / viewport.height;
    final tanHalf = math.tan(fovRadiansY / 2);
    final ndcX = (camX / camZ) / (tanHalf * aspect);
    final ndcY = (camY / camZ) / tanHalf;
    return Offset(
      (ndcX * 0.5 + 0.5) * viewport.width,
      (1 - (ndcY * 0.5 + 0.5)) * viewport.height,
    );
  }
}

/// 物件绕地面转轴翻向洞口。角度为 0 时不转。
class GulpTilt {
  /// 轴不必是单位向量以外的约定；这里给出的是单位轴。
  const GulpTilt({
    required this.axisX,
    required this.axisY,
    required this.axisZ,
    required this.angle,
  });

  /// 转轴的横向分量。
  final double axisX;

  /// 转轴的竖向分量。翻倒时为 0。
  final double axisY;

  /// 转轴的纵深分量。
  final double axisZ;

  /// 旋转角，弧度。正值让顶部倒向洞口。
  final double angle;

  /// 按洞和物件的地面位置取转轴。
  ///
  /// 右手系里，绕 `(dz, 0, -dx)` 的正角把朝上的方向转到洞口。
  static GulpTilt of({
    required double fromX,
    required double fromZ,
    required double holeX,
    required double holeZ,
    required double pose,
    required PropRole role,
    required PropMotion motion,
    required double amp,
    required double phase,
  }) {
    final dx = holeX - fromX;
    final dz = holeZ - fromZ;
    final length = math.sqrt(dx * dx + dz * dz);
    final axisX = length < 1e-4 ? 1.0 : dz / length;
    final axisZ = length < 1e-4 ? 0.0 : -dx / length;
    final lean =
        pose.clamp(0.0, 1.0) *
        switch (role) {
          PropRole.tower => 1.35,
          PropRole.house => 1.15,
          PropRole.taxi || PropRole.car || PropRole.truck => 1.05,
          PropRole.crumb || PropRole.small => 0.95,
        };
    final wobble = motion == PropMotion.wobble
        ? math.sin(phase * CityMetrics.wobbleTurns * math.pi * 2) * 0.22 * amp
        : 0.0;
    return GulpTilt(axisX: axisX, axisY: 0, axisZ: axisZ, angle: lean + wobble);
  }
}
