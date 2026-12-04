import 'key_value_store.dart';

/// 按游戏保存的一段进度文本。
///
/// 壳只负责存取，不解析内容。存储键为 `progress.` 加上游戏 id，
/// 因此不同游戏的进度互不覆盖。尚未写入时 [read] 返回 `null`。
class ProgressStore {
  const ProgressStore(this._store);

  final KeyValueStore _store;

  /// 读取 [gameId] 的进度。没有记录时返回 `null`。
  String? read(String gameId) => _store.getString(_key(gameId));

  /// 覆盖 [gameId] 的进度。[data] 原样保存。
  Future<void> write(String gameId, String data) {
    return _store.setString(_key(gameId), data);
  }

  String _key(String gameId) => 'progress.$gameId';
}
