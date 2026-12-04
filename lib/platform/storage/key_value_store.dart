import 'package:shared_preferences/shared_preferences.dart';

/// 设置和进度共用的小型键值存储。
///
/// 把 [SharedPreferences] 收成这个接口后，测试可以用 [MemoryStore]
/// 替换系统偏好。读取不存在的键，或读到的值类型不符时，返回 `null`。
abstract interface class KeyValueStore {
  /// 读取字符串。键不存在或类型不符时返回 `null`。
  String? getString(String key);

  /// 读取布尔值。键不存在或类型不符时返回 `null`。
  bool? getBool(String key);

  /// 读取浮点数。键不存在或类型不符时返回 `null`。
  double? getDouble(String key);

  /// 写入字符串，覆盖同名键。
  Future<void> setString(String key, String value);

  /// 写入布尔值，覆盖同名键。
  Future<void> setBool(String key, bool value);

  /// 写入浮点数，覆盖同名键。
  Future<void> setDouble(String key, double value);

  /// 删除 [key]。键不存在时也正常完成。
  Future<void> remove(String key);
}

/// 进程内映射实现，供测试和未接系统偏好时使用。
///
/// [getDouble] 接受 `double`，也把 `int` 转成 `double`，
/// 这样用整数字面量初始化地图不会读成 `null`。
class MemoryStore implements KeyValueStore {
  MemoryStore([Map<String, Object?> values = const {}])
    : _values = Map<String, Object?>.of(values);

  final Map<String, Object?> _values;

  @override
  String? getString(String key) => _values[key] as String?;

  @override
  bool? getBool(String key) => _values[key] as bool?;

  @override
  double? getDouble(String key) {
    final value = _values[key];
    if (value is double) {
      return value;
    }
    if (value is int) {
      return value.toDouble();
    }
    return null;
  }

  @override
  Future<void> setString(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> setBool(String key, bool value) async {
    _values[key] = value;
  }

  @override
  Future<void> setDouble(String key, double value) async {
    _values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _values.remove(key);
  }
}

/// 把 [KeyValueStore] 接到 [SharedPreferences]。
///
/// 类型转换交给插件：用错误的类型读取同一个键时返回 `null`。
class PreferencesStore implements KeyValueStore {
  PreferencesStore(this._preferences);

  final SharedPreferences _preferences;

  @override
  String? getString(String key) => _preferences.getString(key);

  @override
  bool? getBool(String key) => _preferences.getBool(key);

  @override
  double? getDouble(String key) => _preferences.getDouble(key);

  @override
  Future<void> setString(String key, String value) {
    return _preferences.setString(key, value);
  }

  @override
  Future<void> setBool(String key, bool value) {
    return _preferences.setBool(key, value);
  }

  @override
  Future<void> setDouble(String key, double value) {
    return _preferences.setDouble(key, value);
  }

  @override
  Future<void> remove(String key) {
    return _preferences.remove(key);
  }
}
