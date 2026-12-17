import 'dart:math' as math;

import 'city_metrics.dart';

/// 物件在吞噬规则里的角色。
///
/// 门槛和增量决定能不能吞、吞下后长多少。
/// 角色只决定翻落时长、轮廓和哪一次要报里程碑。
enum PropRole {
  /// 开局就能吞的碎屑。
  crumb,

  /// 路锥、纸箱这一档。
  small,

  /// 轿车。吃完这一档，出租车才够得到。
  car,

  /// 路上那辆会先晃再掉进去的出租车。
  taxi,

  /// 货车。
  truck,

  /// 房屋。少吃一栋就够不到大楼。
  house,

  /// 摩天大楼。吞下它即胜利。
  tower,
}

/// 城区里一件摆好的东西。位置和尺寸在开局时定死。
class PropSpec {
  /// 各字段在整局内不变。
  const PropSpec({
    required this.id,
    required this.role,
    required this.x,
    required this.z,
    required this.span,
    required this.growth,
    required this.foot,
    required this.height,
  });

  /// 稳定标识。同一张城区里不重复。
  final String id;

  /// 规则和画面共用的角色。
  final PropRole role;

  /// 底座中心的横向位置。
  final double x;

  /// 底座中心的纵深。越大越靠近大楼。
  final double z;

  /// 洞半径至少要到这个值才吞得下。
  final double span;

  /// 翻落完成后洞半径增加这么多。大楼不加。
  final double growth;

  /// 底座半径。只参与洞沿相交，不参与门槛比较。
  final double foot;

  /// 立面高度。只用于画面。
  final double height;
}

/// 一局玩具城的摆放。
///
/// 碎屑环绕起点。出租车在路中央，轿车在两侧，
/// 所以直线走会先撞上还太大的出租车。
/// 房屋离大楼够远，坐在房屋上时洞沿还碰不到楼。
abstract final class CityPlan {
  /// 按从近到远的顺序摆好全部物件。
  static List<PropSpec> build() {
    final props = <PropSpec>[];
    const ring = 52.0;
    for (var index = 0; index < 8; index++) {
      final angle = index * math.pi / 4;
      props.add(
        _prop(
          id: 'crumb-$index',
          role: PropRole.crumb,
          x: CityMetrics.startX + ring * math.cos(angle),
          z: CityMetrics.startZ + ring * math.sin(angle),
          span: 16,
          growth: 1.5,
          foot: 6,
          height: 12,
        ),
      );
    }
    const smalls = <(double, double)>[
      (220, 280),
      (400, 300),
      (580, 280),
      (280, 380),
      (520, 380),
    ];
    for (var index = 0; index < smalls.length; index++) {
      final (x, z) = smalls[index];
      props.add(
        _prop(
          id: 'small-$index',
          role: PropRole.small,
          x: x,
          z: z,
          span: 26,
          growth: 3,
          foot: 9,
          height: 22,
        ),
      );
    }
    const cars = <(double, double)>[(92, 500), (708, 540), (100, 660)];
    for (var index = 0; index < cars.length; index++) {
      final (x, z) = cars[index];
      props.add(
        _prop(
          id: 'car-$index',
          role: PropRole.car,
          x: x,
          z: z,
          span: 40,
          growth: 6,
          foot: 14,
          height: 18,
        ),
      );
    }
    props.add(
      _prop(
        id: 'taxi',
        role: PropRole.taxi,
        x: CityMetrics.startX,
        z: 560,
        span: CityMetrics.taxiSpan,
        growth: 12,
        foot: 16,
        height: 20,
      ),
    );
    const trucks = <(double, double)>[(250, 800), (560, 840)];
    for (var index = 0; index < trucks.length; index++) {
      final (x, z) = trucks[index];
      props.add(
        _prop(
          id: 'truck-$index',
          role: PropRole.truck,
          x: x,
          z: z,
          span: 70,
          growth: 14,
          foot: 18,
          height: 28,
        ),
      );
    }
    const houses = <(double, double)>[(170, 1040), (630, 1100)];
    for (var index = 0; index < houses.length; index++) {
      final (x, z) = houses[index];
      props.add(
        _prop(
          id: 'house-$index',
          role: PropRole.house,
          x: x,
          z: z,
          span: 96,
          growth: 22,
          foot: 22,
          height: 52,
        ),
      );
    }
    props.add(
      _prop(
        id: 'tower',
        role: PropRole.tower,
        x: CityMetrics.startX,
        z: 1480,
        span: CityMetrics.towerSpan,
        growth: 0,
        foot: 28,
        height: 168,
      ),
    );
    return props;
  }

  static PropSpec _prop({
    required String id,
    required PropRole role,
    required double x,
    required double z,
    required double span,
    required double growth,
    required double foot,
    required double height,
  }) {
    return PropSpec(
      id: id,
      role: role,
      x: x,
      z: z,
      span: span,
      growth: growth,
      foot: foot,
      height: height,
    );
  }
}
