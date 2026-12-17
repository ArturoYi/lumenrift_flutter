/// 「吞咽之城」的尺寸、城区和时长。
///
/// 半径、门槛和增量用同一套地面单位。满吃约到 145，
/// 摩天大楼的门槛是 132；少吃一栋房屋会停在 123。
abstract final class CityMetrics {
  /// 开局洞半径。
  static const startRadius = 16.0;

  /// 摩天大楼的门槛。洞半径达到它才会倾倒。
  static const towerSpan = 132.0;

  /// 出租车的门槛。碎屑和小物吃完还不够，轿车吃完才够。
  static const taxiSpan = 58.0;

  /// 城区宽。终局洞半径大约 145，城区要比洞大出一圈，
  /// 否则吃完房屋时洞沿已经盖住大楼。
  static const width = 800.0;

  /// 城区深。近处是起点，深处是大楼。
  static const depth = 1600.0;

  /// 洞开局的横向位置。
  static const startX = 400.0;

  /// 洞开局的纵深。
  static const startZ = 140.0;

  /// 满偏时的地面速度，单位每秒。
  static const maxSpeed = 148.0;

  /// 一局倒计时，秒。咬住大楼后不再减少。
  static const roundSeconds = 75.0;

  /// 普通物件翻进洞口的时长，秒。
  static const tipSeconds = 0.35;

  /// 摩天大楼倾倒的时长，秒。
  static const towerTipSeconds = 2.0;

  /// 离开洞沿后，晃动幅度每秒收回多少。
  static const wobbleDecay = 2.5;

  /// 晃动每秒来回的次数。只影响画面。
  static const wobbleTurns = 8.0;

  /// 纵深投到画面时的压缩。越接近 1，越像视频里的高角度俯视。
  static const oblique = 0.7;

  /// 洞的屏幕宽度占短边的比例。镜头据此收回，街上的楼还留在画面里。
  static const holeShare = 0.16;

  /// 镜头最大放大，避免开局贴得太近。
  static const maxZoom = 4.0;

  /// 把地面纵深投成画面纵坐标。深处在画面上方。
  static double projectY(double z) => (depth - z) * oblique;

  /// 城区投到画面后的高度。
  static double get projectedDepth => depth * oblique;
}
