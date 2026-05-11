import 'package:hive_flutter/hive_flutter.dart';
import 'package:nearnow/core/constants/app_constants.dart';

class SettingsStorage {
  SettingsStorage(this._box);

  final Box<dynamic> _box;

  static Future<SettingsStorage> open() async {
    final box = await Hive.openBox(AppConstants.hiveSettingsBox);
    return SettingsStorage(box);
  }

  static const _kTheme = 'themeMode';
  static const _kEmergency = 'emergencyRed';
  static const _kAutoRefresh = 'autoRefresh';

  String get themeModeName =>
      _box.get(_kTheme, defaultValue: 'system') as String;

  Future<void> setThemeModeName(String value) => _box.put(_kTheme, value);

  bool get emergencyRed =>
      _box.get(_kEmergency, defaultValue: false) as bool;

  Future<void> setEmergencyRed(bool value) => _box.put(_kEmergency, value);

  bool get autoRefresh =>
      _box.get(_kAutoRefresh, defaultValue: false) as bool;

  Future<void> setAutoRefresh(bool value) => _box.put(_kAutoRefresh, value);
}
