import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'splash_view.dart';
import 'splash_view_model.dart';

/// 启动页。
///
/// 打开应用时先停在这里。进度走完，或点按进入，调用 [onDone] 一次。
/// 标志沿用光隙线稿，颜色只取当前主题的主色，浅色和深色都跟着壳层走。
class SplashPage extends StatelessWidget {
  /// [onDone] 在离开这一页时调用。
  const SplashPage({super.key, required this.onDone});

  /// 自动离开前的停留。
  static const hold = SplashViewModel.hold;

  /// 停留结束或点按进入时调用。
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [splashFinishedProvider.overrideWithValue(onDone)],
      child: const SplashView(),
    );
  }
}
