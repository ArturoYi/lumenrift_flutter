import 'dart:math';

import 'shaft_metrics.dart';

/// 一层井壁：哪些格子有砖，哪些砖上有金币。
///
/// [bricks] 长度为 [ShaftMetrics.columns]。[coins] 里的列号一定落在有砖的格子上。
class FloorPlan {
  /// [y] 是砖顶的井内坐标，向下为正。
  FloorPlan({
    required this.index,
    required this.y,
    required this.bricks,
    required this.coins,
  });

  /// 从井口数起的层号。0 是发球层。
  final int index;

  /// 砖顶的井内 Y。
  final double y;

  /// 下标是列号。真表示这块砖还在。
  final List<bool> bricks;

  /// 有金币的列。收下后从这里移除。
  final Set<int> coins;

  /// 这一列有砖。列号超出井宽时为假。
  bool solidAt(int column) {
    return column >= 0 && column < bricks.length && bricks[column];
  }
}

/// 生成第 [index] 层。
///
/// 发球层只挖中间一组，并且不放金币。
/// 其余层先在 7 组里抽 1 组或 2 组不相邻的组，再把整组 3 格挖空。
/// 金币数是 `0 .. 砖数-1`，可以是 0，也不会铺满每一块砖。
FloorPlan buildFloor({
  required int index,
  required double y,
  required Random random,
}) {
  final bricks = List<bool>.filled(ShaftMetrics.columns, true);
  for (final group in _gapGroups(index, random)) {
    final start = group * ShaftMetrics.groupSize;
    for (var offset = 0; offset < ShaftMetrics.groupSize; offset++) {
      bricks[start + offset] = false;
    }
  }

  final open = <int>[
    for (var column = 0; column < ShaftMetrics.columns; column++)
      if (bricks[column]) column,
  ];
  final coins = <int>{};
  if (index != 0 && open.isNotEmpty) {
    final count = random.nextInt(open.length);
    open.shuffle(random);
    coins.addAll(open.take(count));
  }

  return FloorPlan(index: index, y: y, bricks: bricks, coins: coins);
}

/// 缺口所在的组号。组号从左到右是 0 到 6。
///
/// 两组之间的组号至少差 2，中间隔着一整组砖，不会并成 6 格宽的洞。
List<int> _gapGroups(int index, Random random) {
  if (index == 0) {
    return const [3];
  }
  if (random.nextBool()) {
    return [random.nextInt(ShaftMetrics.groups)];
  }
  final pairs = <List<int>>[
    for (var left = 0; left < ShaftMetrics.groups; left++)
      for (var right = left + 2; right < ShaftMetrics.groups; right++)
        [left, right],
  ];
  return pairs[random.nextInt(pairs.length)];
}
