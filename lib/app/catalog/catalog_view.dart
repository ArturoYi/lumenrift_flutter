import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lumenrift_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../games/game_module.dart';
import '../../games/game_taxonomy.dart';
import '../../shell/catalog_layout.dart';
import 'catalog_card.dart';
import 'catalog_view_model.dart';

export 'catalog_card.dart' show CatalogGameTile;

/// 目录页的视图。筛选结果来自 [CatalogViewModel]，顶栏进入设置页。
///
/// 采用深灰科技背景与半透明毛玻璃瓷片卡片，所有卡片大小、圆角、间距与对齐方式完全统一。
class CatalogView extends ConsumerWidget {
  /// 放在目录页的 ViewModel 下面。
  const CatalogView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selection = ref.watch(catalogViewModelProvider);
    final vm = ref.read(catalogViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: CatalogStyle.bgTop,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: CatalogStyle.frostInk,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        centerTitle: true,
        title: Text(
          l10n.appTitle,
          style: const TextStyle(
            color: CatalogStyle.frostInk,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        actions: [
          IconButton(
            tooltip: l10n.settings,
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _TechCatalogBackdrop(),
          SafeArea(
            child: vm.modules.isEmpty
                ? const _EmptyCatalog()
                : _CatalogBody(
                    visible: vm.visible,
                    classifications: vm.classifications,
                    axis: selection.axis,
                    facet: selection.facet,
                    onAxis: vm.selectAxis,
                    onFacet: vm.selectFacet,
                  ),
          ),
        ],
      ),
    );
  }
}

/// 深灰科技背景：柔和冷灰渐变、环境科技光晕与极淡点阵纹理，衬托毛玻璃瓷片卡片。
class _TechCatalogBackdrop extends StatelessWidget {
  const _TechCatalogBackdrop();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  CatalogStyle.bgTop,
                  CatalogStyle.bgMiddle,
                  CatalogStyle.bgBottom,
                ],
                stops: [0.0, 0.45, 1.0],
              ),
            ),
          ),
          // 左上冷青光晕
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-0.85, -0.78),
                radius: 1.05,
                colors: [
                  CatalogStyle.ambientCyan.withValues(alpha: 0.14),
                  CatalogStyle.ambientCyan.withValues(alpha: 0.03),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.48, 1.0],
              ),
            ),
          ),
          // 右下深蓝科技光晕
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.9, 0.85),
                radius: 1.15,
                colors: [
                  CatalogStyle.ambientBlue.withValues(alpha: 0.13),
                  CatalogStyle.ambientBlue.withValues(alpha: 0.02),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.52, 1.0],
              ),
            ),
          ),
          // 极细科技微点阵质感
          const CustomPaint(painter: _TechDotGridPainter()),
        ],
      ),
    );
  }
}

class _TechDotGridPainter extends CustomPainter {
  const _TechDotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 28.0;
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.032)
      ..style = PaintingStyle.fill;

    for (var y = spacing * 0.5; y < size.height; y += spacing) {
      for (var x = spacing * 0.5; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 0.9, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TechDotGridPainter oldDelegate) => false;
}

/// 目录里还没有游戏时的标题和说明。
class _EmptyCatalog extends StatelessWidget {
  const _EmptyCatalog();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.catalogEmptyTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: CatalogStyle.frostInk,
                fontSize: 26,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.catalogEmptyBody,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: CatalogStyle.mutedInk,
                fontSize: 15,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CatalogBody extends StatelessWidget {
  const _CatalogBody({
    required this.visible,
    required this.classifications,
    required this.axis,
    required this.facet,
    required this.onAxis,
    required this.onFacet,
  });

  final List<GameModule> visible;
  final List<GameClassification> classifications;
  final TaxonomyAxis axis;
  final Object? facet;
  final ValueChanged<TaxonomyAxis> onAxis;
  final ValueChanged<Object?> onFacet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (visible.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            l10n.catalogFilterEmpty,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: CatalogStyle.mutedInk,
              fontSize: 15,
              height: 1.45,
            ),
          ),
        ),
      );
    }
    return _CatalogGrid(modules: visible);
  }
}

/// 规范化的游戏卡片网格列表。
///
/// 通过 [CatalogLayout.resolve] 统一计算列数、对称页边距、卡片宽与高，
/// 网格整体水平居中，所有卡片尺寸、间距、圆角与内部元素对齐方式完全一致。
class _CatalogGrid extends StatelessWidget {
  const _CatalogGrid({required this.modules});

  final List<GameModule> modules;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final metrics = CatalogLayout.resolve(constraints.maxWidth);
        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: metrics.contentWidth + metrics.horizontalInset * 2,
            height: constraints.maxHeight,
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(
                context,
              ).copyWith(scrollbars: false),
              child: GridView.builder(
                padding: EdgeInsets.fromLTRB(
                  metrics.horizontalInset,
                  16,
                  metrics.horizontalInset,
                  32,
                ),
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: metrics.columns,
                  mainAxisExtent: metrics.itemHeight,
                  crossAxisSpacing: metrics.gap,
                  mainAxisSpacing: metrics.gap,
                ),
                itemCount: modules.length,
                itemBuilder: (context, index) {
                  final module = modules[index];
                  return CatalogGameTile(
                    key: ValueKey(module.id),
                    module: module,
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
