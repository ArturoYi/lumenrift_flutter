import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// 单次布局计算出的目录网格几何参数。
///
/// 同一屏内所有卡片共享完全一致的 [itemWidth]、[itemHeight] 与 [gap]，
/// 容器整体水平居中、左右留白对称，确保对齐方式完全统一。
@immutable
class CatalogGridMetrics {
  /// 构造目录网格尺寸快照。
  const CatalogGridMetrics({
    required this.columns,
    required this.horizontalInset,
    required this.gap,
    required this.contentWidth,
    required this.itemWidth,
    required this.itemHeight,
  });

  /// 当前视口下的列数。
  final int columns;

  /// 左右对称页边距。
  final double horizontalInset;

  /// 横向与纵向统一的卡片间距。
  final double gap;

  /// 网格内容区总宽（不含左右页边距）。
  final double contentWidth;

  /// 每张卡片统一宽度。
  final double itemWidth;

  /// 每张卡片统一高度。
  final double itemHeight;
}

/// 目录卡片列表的统一栅格与尺寸规范。
///
/// 遵循 8px 栅格体系：移动端默认双列铺满并左右对称，平板三列、桌面四列，
/// 超宽屏限制最大内容宽度并水平居中，保证所有卡片尺寸、比例与对齐方式完全统一。
abstract final class CatalogLayout {
  /// 统一卡片圆角。
  static const cardRadius = 20.0;

  /// 统一按钮圆角。
  static const buttonRadius = 12.0;

  /// 卡片之间的统一间距（横纵一致）。
  static const gap = 16.0;

  /// 移动端左右对称页边距。
  static const inset = 16.0;

  /// 宽屏左右对称页边距。
  static const wideInset = 24.0;

  /// 宽屏内容区最大宽度，超出时水平居中。
  static const maxContentWidth = 1120.0;

  /// 卡片目标宽高比（宽 / 高），约 2:3 的现代移动端游戏竖卡比例。
  static const cardAspectRatio = 0.66;

  /// 窄屏下的卡片保底高度，避免主视觉与操作区局促或溢出。
  static const minCardHeight = 236.0;

  /// 大屏下的卡片高度上限，保持高保真信息密度。
  static const maxCardHeight = 360.0;

  /// 顶部封面主视觉区域占整张卡片高度的比例（70%）。
  static const coverRatio = 0.70;

  /// 按当前视口宽度 [viewportWidth] 决定列数。
  static int columns(double viewportWidth) {
    if (viewportWidth < 300) {
      return 1;
    }
    if (viewportWidth < 640) {
      return 2;
    }
    if (viewportWidth < 960) {
      return 3;
    }
    return 4;
  }

  /// 计算当前视口宽度下的完整网格参数。
  static CatalogGridMetrics resolve(double viewportWidth) {
    final horizontalInset = viewportWidth >= 720 ? wideInset : inset;
    final boundedWidth = math.min(viewportWidth, maxContentWidth);
    final available = math.max(0.0, boundedWidth - horizontalInset * 2);
    final count = columns(viewportWidth);
    final totalGap = math.max(0, count - 1) * gap;
    final itemWidth = math.max(0.0, (available - totalGap) / count);
    final rawHeight = itemWidth > 0 ? itemWidth / cardAspectRatio : minCardHeight;
    final itemHeight = rawHeight.clamp(minCardHeight, maxCardHeight).toDouble();
    return CatalogGridMetrics(
      columns: count,
      horizontalInset: horizontalInset,
      gap: gap,
      contentWidth: available,
      itemWidth: itemWidth,
      itemHeight: itemHeight,
    );
  }
}
