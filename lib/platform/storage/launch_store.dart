import 'key_value_store.dart';

/// 是否首次启动。
///
/// 壳只存这一位。键为 [launchedKey]，值为 true 表示已经完成过一次启动。
/// 尚未写入时 [read] 返回 true。启动流程结束时调用 [write]，之后返回 false。
class LaunchStore {
  const LaunchStore(this._store);

  final KeyValueStore _store;

  /// 已经完成过一次启动。
  static const launchedKey = 'app.launched';

  /// 是否首次启动。没有记录，或读到的值不是 true 时，返回 true。
  bool read() => _store.getBool(launchedKey) != true;

  /// 记为已经启动过。重复调用仍写入 true。
  Future<void> write() {
    return _store.setBool(launchedKey, true);
  }
}
