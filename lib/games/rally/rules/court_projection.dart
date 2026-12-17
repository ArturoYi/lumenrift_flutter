import 'court_metrics.dart';

/// 投影到画面上的一个点。[scale] 是该深度上每个球场单位对应的像素。
class CourtPoint {
  /// 画面坐标 [x]、[y]，以及 [scale]。
  const CourtPoint(this.x, this.y, this.scale);

  /// 画面横坐标，向右为正。
  final double x;

  /// 画面纵坐标，向下为正。
  final double y;

  /// 每个球场单位的像素数。远处更小。
  final double scale;
}

/// 球场到画面的透视。玩家所在深度上可以反算横向位置。
abstract final class CourtProjection {
  /// 把球场点投到 [viewWidth] × [viewHeight] 的画面上。
  static CourtPoint project({
    required double x,
    required double y,
    required double z,
    required double viewWidth,
    required double viewHeight,
  }) {
    final depth = z - CourtMetrics.cameraZ;
    final px = viewWidth * CourtMetrics.lateral / depth;
    final py = viewHeight * CourtMetrics.vertical / depth;
    return CourtPoint(
      viewWidth / 2 + x * px,
      viewHeight * CourtMetrics.horizon + (CourtMetrics.cameraY - y) * py,
      px,
    );
  }

  /// 已知纵深 [z] 时，把画面横坐标换回球场横向位置。
  static double unprojectX({
    required double screenX,
    required double z,
    required double viewWidth,
  }) {
    final depth = z - CourtMetrics.cameraZ;
    final px = viewWidth * CourtMetrics.lateral / depth;
    return (screenX - viewWidth / 2) / px;
  }
}
