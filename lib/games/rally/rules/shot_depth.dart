/// 回球落在对手半场的远近。
enum ShotDepth {
  /// 刚过网。
  drop,

  /// 中场。
  mid,

  /// 靠近对手底线。
  deep,
}

/// [ShotDepth] 对应的落点和基准飞行时间。
extension ShotDepthPlan on ShotDepth {
  /// 第一落点的纵深。都在网的对面，深度越大越靠近对手。
  double get bounceZ {
    return switch (this) {
      ShotDepth.drop => 11.6,
      ShotDepth.mid => 13.6,
      ShotDepth.deep => 15.2,
    };
  }

  /// 拍面为 0° 时的飞行时间。
  double get flight {
    return switch (this) {
      ShotDepth.drop => 0.86,
      ShotDepth.mid => 1.02,
      ShotDepth.deep => 1.18,
    };
  }
}
