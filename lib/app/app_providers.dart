import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_scope.dart';

/// 进程级依赖。
///
/// 应用根组件用入口注入的那一组覆盖它。页面只读取，不负责释放。
final appDependenciesProvider = Provider<AppDependencies>((ref) {
  throw StateError('应用依赖尚未注入');
});
