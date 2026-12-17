import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lumenrift_flutter/app/lumen_theme.dart';
import 'package:lumenrift_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'splash_view_model.dart';

/// 启动页的视图。只读 [SplashViewModel]，点按进入时调用 [SplashViewModel.enter]。
class SplashView extends ConsumerStatefulWidget {
  /// 放在启动页的 ViewModel 下面。
  const SplashView({super.key});

  /// 标志边长。
  static const markExtent = 96.0;

  @override
  ConsumerState<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends ConsumerState<SplashView>
    with SingleTickerProviderStateMixin {
  late final SplashViewModel _model;

  @override
  void initState() {
    super.initState();
    _model = ref.read(splashViewModelProvider.notifier)..bind(this);
  }

  @override
  void dispose() {
    _model.unbind();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = LumenText.of(context);
    final primary = Theme.of(context).colorScheme.primary;
    // 停留走完才离开。进度不画成条子，加载由方块循环表示。
    ref.watch(splashViewModelProvider);
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _SplashWash(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 24, 32, 24),
              child: Column(
                children: [
                  const Spacer(),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 40,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(l10n.appTitle, style: text.display),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.splashCaption,
                    textAlign: TextAlign.center,
                    style: text.body,
                  ),
                  const SizedBox(height: 32),
                  const Spacer(),
                  TextButton(
                    key: const ValueKey('splash-enter'),
                    style: TextButton.styleFrom(
                      foregroundColor: primary,
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      tapTargetSize: MaterialTapTargetSize.padded,
                    ),
                    onPressed: _model.enter,
                    child: Text(
                      l10n.splashEnter,
                      style: text.section.copyWith(color: primary),
                    ),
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

/// 标志背后一层很淡的主色，边缘退回页底。
class _SplashWash extends StatelessWidget {
  const _SplashWash();

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -0.2),
          radius: 0.85,
          colors: [
            primary.withValues(alpha: 0.14),
            primary.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}
