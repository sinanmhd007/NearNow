import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nearnow/data/services/settings_storage.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._storage)
      : super(
          SettingsState(
            themeMode: _themeFromName(_storage.themeModeName),
            emergencyRed: _storage.emergencyRed,
            autoRefresh: _storage.autoRefresh,
          ),
        );

  final SettingsStorage _storage;

  static ThemeMode _themeFromName(String name) {
    return switch (name) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static String _nameFromTheme(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _storage.setThemeModeName(_nameFromTheme(mode));
    emit(state.copyWith(themeMode: mode));
  }

  Future<void> toggleEmergencyRed() async {
    final next = !state.emergencyRed;
    await _storage.setEmergencyRed(next);
    emit(state.copyWith(emergencyRed: next));
  }

  Future<void> toggleAutoRefresh() async {
    final next = !state.autoRefresh;
    await _storage.setAutoRefresh(next);
    emit(state.copyWith(autoRefresh: next));
  }
}

class SettingsState {
  const SettingsState({
    required this.themeMode,
    required this.emergencyRed,
    required this.autoRefresh,
  });

  final ThemeMode themeMode;
  final bool emergencyRed;
  final bool autoRefresh;

  SettingsState copyWith({
    ThemeMode? themeMode,
    bool? emergencyRed,
    bool? autoRefresh,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      emergencyRed: emergencyRed ?? this.emergencyRed,
      autoRefresh: autoRefresh ?? this.autoRefresh,
    );
  }
}
