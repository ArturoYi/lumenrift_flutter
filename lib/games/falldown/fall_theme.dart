import 'package:material_ui/material_ui.dart';

/// 某一档的地板。球和红线不在这里，跨档时只有砖和金币变。
class FallFloorTone {
  /// 砖身 [brick]、砖上沿 [top]、上沿亮线 [shine]、金币环 [coin]。
  const FallFloorTone({
    required this.brick,
    required this.top,
    required this.shine,
    required this.coin,
  });

  /// 砖身。
  final Color brick;

  /// 砖的上沿，以及发球层。
  final Color top;

  /// 砖上沿的亮线。
  final Color shine;

  /// 金币环。
  final Color coin;
}

/// 「下坠」的一套颜色和文字。
///
/// 只有绯红这一个色相：井壁、砖、金币、小球和红线只差明暗。
/// 升档不换色相，四套地板明度轮流用，相邻两档差得足够一眼看见。
/// 不跟随应用的浅色或深色。
abstract final class FallTheme {
  /// 井壁。绯红压到近黑。
  static const canvas = Color(0xFF14080A);

  /// 标题和结算遮罩。仍能透出井口。
  static const veil = Color(0xCC14080A);

  /// 砖身。
  static const brick = Color(0xFF5C2A30);

  /// 砖的上沿，以及发球层。
  static const brickTop = Color(0xFF8A4048);

  /// 砖上沿的亮线。
  static const brickShine = Color(0xFFB56A72);

  /// 小球。
  static const ball = Color(0xFFF3D4D8);

  /// 小球上的高光。
  static const ballHot = Color(0xFFFFF7F8);

  /// 金币环。
  static const coin = Color(0xFFE07C88);

  /// 按档位轮换的地板。0 档就是上面的砖色。
  static const floorTones = <FallFloorTone>[
    FallFloorTone(brick: brick, top: brickTop, shine: brickShine, coin: coin),
    FallFloorTone(
      brick: Color(0xFF8A4550),
      top: Color(0xFFC47A84),
      shine: Color(0xFFF0C8CC),
      coin: Color(0xFFFFF7F8),
    ),
    FallFloorTone(
      brick: Color(0xFF3A161C),
      top: Color(0xFF6A3038),
      shine: Color(0xFFA06068),
      coin: Color(0xFFC46874),
    ),
    FallFloorTone(
      brick: Color(0xFF6E3038),
      top: Color(0xFFA85864),
      shine: Color(0xFFE0A8AE),
      coin: Color(0xFFF3D4D8),
    ),
  ];

  /// 红线，也是主按钮。
  static const line = Color(0xFFE25064);

  /// 铺在红线上的字。
  static const onLine = Color(0xFF2A1012);

  /// 标题和正文。
  static const text = Color(0xFFF8EEEF);

  /// 次要说明。
  static const caption = Color(0xFFC4AEB2);

  /// 开局标题。
  static const display = TextStyle(
    color: text,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    height: 1.1,
  );

  /// 结算标题。
  static const headline = TextStyle(
    color: text,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.1,
  );

  /// 局内金币数。等宽数字，避免位数变化时左右跳。
  static const score = TextStyle(
    color: text,
    fontSize: 48,
    fontWeight: FontWeight.w700,
    height: 1,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// 结算时的金币数。
  static const result = TextStyle(
    color: line,
    fontSize: 48,
    fontWeight: FontWeight.w700,
    height: 1,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// 舞台说明。
  static const body = TextStyle(color: caption, fontSize: 16, height: 1.4);

  /// 更短的舞台说明。
  static const hint = TextStyle(color: caption, fontSize: 13, height: 1.4);

  /// [tier] 对应的地板。负数按 0 档，超过末档后从头轮换。
  static FallFloorTone floorTone(int tier) {
    final count = floorTones.length;
    final index = tier <= 0 ? 0 : tier % count;
    return floorTones[index];
  }

  /// 主按钮。最小高度 48，圆角 8。
  static final button = FilledButton.styleFrom(
    backgroundColor: line,
    foregroundColor: onLine,
    minimumSize: const Size(160, 48),
    padding: const EdgeInsets.symmetric(horizontal: 24),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(8)),
    ),
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
  );
}
