import 'dart:math' as math;

/// 新方块用的随机源。
///
/// 只有 [nextInt]。对局把空位下标和 2/4 的抽取都交给它，
/// 测试可以按调用顺序喂固定结果。
abstract interface class Rng {
  /// 返回 `0` 到 `max - 1`。`max` 必须大于 0。
  int nextInt(int max);
}

/// 用 [math.Random] 的随机源。
class MathRng implements Rng {
  /// [random] 缺省时用当前时间做种子。
  MathRng([math.Random? random]) : _random = random ?? math.Random();

  final math.Random _random;

  @override
  int nextInt(int max) => _random.nextInt(max);
}
