import 'dart:math' as math;
import 'dart:ui';

import 'package:go_router/go_router.dart';
import 'package:lumenrift_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../games/game_mark.dart';
import '../../games/game_module.dart';
import '../../shell/catalog_layout.dart';

/// 目录页深灰科技与瓷片毛玻璃卡片的视觉常量。
abstract final class CatalogStyle {
  /// 深灰科技背景：顶部基底。
  static const bgTop = Color(0xFF10141C);

  /// 深灰科技背景：中段微亮冷灰。
  static const bgMiddle = Color(0xFF171D28);

  /// 深灰科技背景：底部沉稳深灰。
  static const bgBottom = Color(0xFF0E1219);

  /// 页面左上角冷青科技氛围光。
  static const ambientCyan = Color(0xFF28C8FF);

  /// 页面右下角深靛蓝科技氛围光。
  static const ambientBlue = Color(0xFF3A6EFF);

  /// 卡片底部深色渐变蒙版衔接色。
  static const cardDeepBase = Color(0xFF131822);

  /// 标题蓝青渐变色阶（高亮冰白 -> 亮青 -> 科技蓝）。
  static const titleGradientColors = <Color>[
    Color(0xFFF2FDFF),
    Color(0xFF8BEAFF),
    Color(0xFF3DA8FF),
  ];

  /// 开始游戏按钮默认渐变。
  static const buttonGradientColors = <Color>[
    Color(0xFF00C4FF),
    Color(0xFF1D78F5),
  ];

  /// 开始游戏按钮按下态渐变。
  static const buttonPressedGradientColors = <Color>[
    Color(0xFF24D4FF),
    Color(0xFF338BFF),
  ];

  /// 浅雾灰文字（空态副文案）。
  static const mutedInk = Color(0xFF96A4BC);

  /// 冷白文字（顶栏、空态标题、按钮文字）。
  static const frostInk = Color(0xFFF3F8FF);
}

/// 瓷片质感半透明毛玻璃游戏卡片。
///
/// 卡片严格包含三层核心元素：
/// 1. 顶部占 70% 高度的主视觉封面区 + 底部深色渐变蒙版（无背景 Logo 贴合背景）；
/// 2. 居中蓝青渐变大字加粗标题；
/// 3. 下方一枚醒目的发光「开始游戏」按钮。
///
/// 点击卡片或按钮均进入 `/play/<id>`，长按查看游戏简介。
/// 后续将游戏替换为无背景 PNG/WebP 图标时，直接传入 [coverAsset] 即可无缝贴合。
class CatalogGameTile extends StatefulWidget {
  /// [module] 为对应游戏模块；[coverAsset] 为可选无背景封面图路径；
  /// [caption] 保留为可选兼容字段，规范卡片中不再展示。
  const CatalogGameTile({
    super.key,
    required this.module,
    this.caption,
    this.coverAsset,
  });

  /// 这一格对应的游戏模块。
  final GameModule module;

  /// 保留兼容的可选字段，当前精简规范卡片不显示分类文本。
  final String? caption;

  /// 可选无背景 Logo / 封面图资源路径，提供后将自动贴合背景渲染。
  final String? coverAsset;

  @override
  State<CatalogGameTile> createState() => _CatalogGameTileState();
}

class _CatalogGameTileState extends State<CatalogGameTile> {
  var _pressed = false;
  var _hovered = false;

  void _openGame() {
    context.push('/play/${widget.module.id}');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final outerRadius = BorderRadius.circular(CatalogLayout.cardRadius);
    final innerRadius = BorderRadius.circular(CatalogLayout.cardRadius - 1.1);

    return Tooltip(
      message: widget.module.summary,
      child: Semantics(
        button: true,
        label: '${widget.module.title}，${l10n.catalogStartGame}',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            onTap: _openGame,
            child: AnimatedScale(
              scale: _pressed ? 0.975 : (_hovered ? 1.012 : 1.0),
              duration: const Duration(milliseconds: 130),
              curve: Curves.easeOutCubic,
              child: DecoratedBox(
                // 瓷片外层柔影 + 精细釉面切角描边底框
                decoration: BoxDecoration(
                  borderRadius: outerRadius,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(_hovered ? 0x80EAF8FF : 0x5EE4F5FF),
                      Color(_hovered ? 0x4860D4FF : 0x2B5CC8FF),
                      const Color(0x16FFFFFF),
                    ],
                    stops: const [0.0, 0.42, 1.0],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0x5204070D),
                      blurRadius: _hovered ? 24 : 18,
                      spreadRadius: -2,
                      offset: const Offset(0, 10),
                    ),
                    BoxShadow(
                      color: CatalogStyle.ambientCyan.withValues(
                        alpha: _hovered ? 0.16 : 0.08,
                      ),
                      blurRadius: 22,
                      spreadRadius: -6,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(1.1),
                  child: ClipRRect(
                    borderRadius: innerRadius,
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                      child: DecoratedBox(
                        // 半透明毛玻璃瓷片主体
                        decoration: BoxDecoration(
                          borderRadius: innerRadius,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xC2262F3F),
                              Color(0xB01A212E),
                              Color(0xD9131822),
                            ],
                            stops: [0.0, 0.52, 1.0],
                          ),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final cardWidth = constraints.maxWidth;
                            final cardHeight = constraints.maxHeight;
                            final coverHeight =
                                cardHeight * CatalogLayout.coverRatio;
                            final compact = cardWidth < 176;
                            final horizontalPad = compact ? 12.0 : 16.0;
                            final bottomPad = compact ? 12.0 : 14.0;
                            final buttonHeight = cardWidth >= 210 ? 40.0 : 36.0;
                            final titleSize = cardWidth >= 210
                                ? 21.0
                                : (compact ? 17.5 : 19.0);

                            return Stack(
                              fit: StackFit.expand,
                              children: [
                                // 1. 顶部主视觉封面大图（占 70%）+ 底部深色渐变蒙版
                                Positioned(
                                  top: 0,
                                  left: 0,
                                  right: 0,
                                  height: coverHeight,
                                  child: _GameCoverVisual(
                                    mark: widget.module.mark,
                                    coverAsset: widget.coverAsset,
                                  ),
                                ),

                                // 2. 瓷片表面微妙顶部受光釉面高光
                                const Positioned.fill(
                                  child: IgnorePointer(
                                    child: _PorcelainGlazeOverlay(),
                                  ),
                                ),

                                // 3. 底部统一对齐的标题（蓝青渐变加粗）+ 发光开始按钮
                                Positioned(
                                  left: horizontalPad,
                                  right: horizontalPad,
                                  bottom: bottomPad,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      _GradientTitle(
                                        text: widget.module.title,
                                        fontSize: titleSize,
                                      ),
                                      SizedBox(height: compact ? 10 : 12),
                                      _GlowStartButton(
                                        label: l10n.catalogStartGame,
                                        height: buttonHeight,
                                        pressed: _pressed,
                                        compact: compact,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 瓷片顶部的极淡受光反光膜，增强玻璃/陶瓷切面的通透质感。
class _PorcelainGlazeOverlay extends StatelessWidget {
  const _PorcelainGlazeOverlay();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.11),
            Colors.white.withValues(alpha: 0.02),
            Colors.transparent,
          ],
          stops: const [0.0, 0.16, 0.42],
        ),
      ),
    );
  }
}

/// 蓝青渐变居中大字标题。
class _GradientTitle extends StatelessWidget {
  const _GradientTitle({required this.text, required this.fontSize});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) {
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: CatalogStyle.titleGradientColors,
          stops: [0.0, 0.55, 1.0],
        ).createShader(bounds);
      },
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          height: 1.2,
          shadows: const [
            Shadow(
              color: Color(0x73040A14),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
      ),
    );
  }
}

/// 未来感蓝青发光「开始游戏」按钮。
class _GlowStartButton extends StatelessWidget {
  const _GlowStartButton({
    required this.label,
    required this.height,
    required this.pressed,
    required this.compact,
  });

  final String label;
  final double height;
  final bool pressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(CatalogLayout.buttonRadius);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 130),
      curve: Curves.easeOutCubic,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: pressed
              ? CatalogStyle.buttonPressedGradientColors
              : CatalogStyle.buttonGradientColors,
        ),
        border: Border.all(
          color: Color(pressed ? 0xB8D8F8FF : 0x70B4F0FF),
          width: 0.9,
        ),
        boxShadow: [
          BoxShadow(
            color: Color(pressed ? 0x9900D4FF : 0x6B00C4FF),
            blurRadius: pressed ? 18 : 14,
            spreadRadius: -2,
            offset: const Offset(0, 4),
          ),
          const BoxShadow(
            color: Color(0x451D78F5),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 按钮顶部微弱高光条
          ClipRRect(
            borderRadius: radius,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.24),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.52],
                ),
              ),
            ),
          ),
          Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: CatalogStyle.frostInk,
                fontSize: compact ? 13.0 : 14.0,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                shadows: const [
                  Shadow(
                    color: Color(0x5204162E),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 卡片顶部 70% 主视觉封面区。
///
/// 采用协调大气的深灰蓝青径向聚光底场，将透明无背景 Logo（或默认发光无背景矢量主视觉）
/// 自然悬浮贴合在背景上，并通过底部深色渐变蒙版与下半区域无缝衔接。
class _GameCoverVisual extends StatelessWidget {
  const _GameCoverVisual({required this.mark, this.coverAsset});

  final GameMark mark;
  final String? coverAsset;

  @override
  Widget build(BuildContext context) {
    final accent = _coverAccentFor(mark);
    return LayoutBuilder(
      builder: (context, constraints) {
        final artExtent = math.min(
          constraints.maxWidth * 0.62,
          constraints.maxHeight * 0.64,
        );
        return Stack(
          fit: StackFit.expand,
          children: [
            // 柔和协调的封面氛围底光（与深灰科技背景色调高度统一）
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.14),
                  radius: 0.92,
                  colors: [
                    accent.glow.withValues(alpha: 0.24),
                    accent.secondary.withValues(alpha: 0.10),
                    CatalogStyle.cardDeepBase.withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.56, 1.0],
                ),
              ),
            ),

            // 极淡未来感舞台光环，烘托无背景主视觉中心
            CustomPaint(
              painter: _CoverStagePainter(accent: accent.glow),
            ),

            // 居中偏上的主视觉主体（支持无背景图片资源与发光矢量双轨）
            Align(
              alignment: const Alignment(0, -0.14),
              child: SizedBox.square(
                dimension: artExtent,
                child: _buildArtwork(accent, artExtent),
              ),
            ),

            // 底部深色渐变蒙版，将封面自然融进深灰卡片下半部
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x00131822),
                      Color(0x00131822),
                      Color(0x6E131822),
                      Color(0xD6131822),
                      Color(0xF5131822),
                    ],
                    stops: [0.0, 0.42, 0.68, 0.88, 1.0],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildArtwork(_CoverAccent accent, double extent) {
    final asset = coverAsset;
    if (asset != null && asset.isNotEmpty) {
      return Image.asset(
        asset,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        errorBuilder: (context, error, stackTrace) {
          return _GlowingVectorLogo(mark: mark, accent: accent);
        },
      );
    }
    return _GlowingVectorLogo(mark: mark, accent: accent);
  }
}

class _CoverAccent {
  const _CoverAccent({
    required this.primary,
    required this.secondary,
    required this.glow,
  });

  final Color primary;
  final Color secondary;
  final Color glow;
}

/// 在蓝青冷科技主调内做极克制的微色差，既统一协调又有每款游戏的辨识度。
_CoverAccent _coverAccentFor(GameMark mark) {
  return switch (mark) {
    GameMark.rift => const _CoverAccent(
      primary: Color(0xFFBDF5FF),
      secondary: Color(0xFF38B6FF),
      glow: Color(0xFF28D4FF),
    ),
    GameMark.fall => const _CoverAccent(
      primary: Color(0xFFC8F0FF),
      secondary: Color(0xFF4D94FF),
      glow: Color(0xFF38AEFF),
    ),
    GameMark.rally => const _CoverAccent(
      primary: Color(0xFFC2FFF7),
      secondary: Color(0xFF28C2D8),
      glow: Color(0xFF24D8E6),
    ),
    GameMark.tiles => const _CoverAccent(
      primary: Color(0xFFD0EEFF),
      secondary: Color(0xFF568DFF),
      glow: Color(0xFF44A8FF),
    ),
    GameMark.gulp => const _CoverAccent(
      primary: Color(0xFFB8F8FF),
      secondary: Color(0xFF2FA8E8),
      glow: Color(0xFF1EC8F0),
    ),
  };
}

/// 封面背景极淡的科技聚光同心细环。
class _CoverStagePainter extends CustomPainter {
  const _CoverStagePainter({required this.accent});

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.43);
    final baseRadius = math.min(size.width, size.height) * 0.34;
    final outerPaint = Paint()
      ..color = accent.withValues(alpha: 0.11)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    final innerPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    canvas.drawCircle(center, baseRadius, outerPaint);
    canvas.drawCircle(center, baseRadius * 0.68, innerPaint);
  }

  @override
  bool shouldRepaint(covariant _CoverStagePainter oldDelegate) {
    return oldDelegate.accent != accent;
  }
}

/// 无背景发光悬浮大主视觉（默认矢量实现，与未来无背景 PNG Logo 视觉风格无缝一致）。
class _GlowingVectorLogo extends StatelessWidget {
  const _GlowingVectorLogo({required this.mark, required this.accent});

  final GameMark mark;
  final _CoverAccent accent;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        painter: _GlowingLogoPainter(mark: mark, accent: accent),
      ),
    );
  }
}

class _GlowingLogoPainter extends CustomPainter {
  const _GlowingLogoPainter({required this.mark, required this.accent});

  final GameMark mark;
  final _CoverAccent accent;

  static const _base = 72.0;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / _base;
    canvas.save();
    canvas.translate(
      (size.width - _base * scale) * 0.5,
      (size.height - _base * scale) * 0.5,
    );
    canvas.scale(scale);

    // 底层柔和霓虹光晕，使无背景图形自然贴合封面光场
    final glowStroke = Paint()
      ..color = accent.glow.withValues(alpha: 0.48)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.5);

    final glowFill = Paint()
      ..color = accent.glow.withValues(alpha: 0.42)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);

    // 上层冰白到蓝青渐变主体
    final shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [accent.primary, accent.secondary],
    ).createShader(const Rect.fromLTWH(8, 8, 56, 56));

    final stroke = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fill = Paint()
      ..shader = shader
      ..style = PaintingStyle.fill;

    final softFill = Paint()
      ..color = accent.secondary.withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;

    _drawMark(canvas, glowStroke, glowFill, softFill, isGlow: true);
    _drawMark(canvas, stroke, fill, softFill, isGlow: false);

    canvas.restore();
  }

  void _drawMark(
    Canvas canvas,
    Paint stroke,
    Paint fill,
    Paint softFill, {
    required bool isGlow,
  }) {
    switch (mark) {
      case GameMark.rift:
        _drawRift(canvas, stroke, fill, isGlow);
      case GameMark.fall:
        _drawFall(canvas, stroke, fill, isGlow);
      case GameMark.rally:
        _drawRally(canvas, stroke, fill, softFill, isGlow);
      case GameMark.tiles:
        _drawTiles(canvas, stroke, fill, softFill, isGlow);
      case GameMark.gulp:
        _drawGulp(canvas, stroke, fill, softFill, isGlow);
    }
  }

  void _drawRift(Canvas canvas, Paint stroke, Paint fill, bool isGlow) {
    canvas.drawCircle(const Offset(36, 15), 4.6, fill);
    if (!isGlow) {
      canvas.drawCircle(
        const Offset(36, 15),
        8.5,
        Paint()
          ..color = accent.primary.withValues(alpha: 0.32)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
    final crack = Path()
      ..moveTo(36, 25)
      ..lineTo(27, 38)
      ..lineTo(45, 44)
      ..lineTo(28, 53)
      ..lineTo(36, 62);
    canvas.drawPath(crack, stroke);
  }

  void _drawFall(Canvas canvas, Paint stroke, Paint fill, bool isGlow) {
    canvas.drawCircle(const Offset(36, 21), 6.2, fill);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(11, 37, 18, 8.5),
        const Radius.circular(3.5),
      ),
      fill,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(43, 37, 18, 8.5),
        const Radius.circular(3.5),
      ),
      fill,
    );
    canvas.drawLine(const Offset(18, 57), const Offset(54, 57), stroke);
    if (!isGlow) {
      canvas.drawLine(
        const Offset(36, 30),
        const Offset(36, 48),
        Paint()
          ..color = accent.primary.withValues(alpha: 0.35)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _drawRally(
    Canvas canvas,
    Paint stroke,
    Paint fill,
    Paint softFill,
    bool isGlow,
  ) {
    final court = Path()
      ..moveTo(24, 15)
      ..lineTo(48, 15)
      ..lineTo(60, 57)
      ..lineTo(12, 57)
      ..close();
    if (!isGlow) {
      canvas.drawPath(court, softFill);
    }
    canvas.drawPath(court, stroke);
    canvas.drawLine(const Offset(19, 36), const Offset(53, 36), stroke);
    canvas.drawCircle(const Offset(41, 25), 4.5, fill);
  }

  void _drawGulp(
    Canvas canvas,
    Paint stroke,
    Paint fill,
    Paint softFill,
    bool isGlow,
  ) {
    if (!isGlow) {
      canvas.drawCircle(const Offset(36, 46), 15.5, softFill);
    }
    canvas.drawCircle(const Offset(36, 46), 15.5, stroke);
    canvas.drawCircle(const Offset(36, 46), 6.0, fill);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(29, 12, 14, 19),
        const Radius.circular(3.5),
      ),
      fill,
    );
  }

  void _drawTiles(
    Canvas canvas,
    Paint stroke,
    Paint fill,
    Paint softFill,
    bool isGlow,
  ) {
    const tile = 20.0;
    const gap = 5.0;
    const origin = 13.5;
    for (var row = 0; row < 2; row++) {
      for (var column = 0; column < 2; column++) {
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            origin + column * (tile + gap),
            origin + row * (tile + gap),
            tile,
            tile,
          ),
          const Radius.circular(4.5),
        );
        final filled = row == 0 && column == 0;
        if (filled) {
          canvas.drawRRect(rect, fill);
        } else {
          if (!isGlow) {
            canvas.drawRRect(rect, softFill);
          }
          canvas.drawRRect(rect, stroke);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GlowingLogoPainter oldDelegate) {
    return oldDelegate.mark != mark || oldDelegate.accent != accent;
  }
}
