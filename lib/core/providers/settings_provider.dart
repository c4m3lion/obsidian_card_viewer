import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Keys
const _kVaultPath = 'vault_path';
const _kThemeMode = 'theme_mode';
const _kViewType = 'view_type'; // 'grid' | 'list'

class AppSettings {
  final String? vaultPath;
  final ThemeMode themeMode;
  final String viewType;

  const AppSettings({
    required this.vaultPath,
    required this.themeMode,
    required this.viewType,
  });

  AppSettings copyWith({
    Object? vaultPath = _sentinel,
    ThemeMode? themeMode,
    String? viewType,
  }) {
    return AppSettings(
      vaultPath: vaultPath == _sentinel ? this.vaultPath : vaultPath as String?,
      themeMode: themeMode ?? this.themeMode,
      viewType: viewType ?? this.viewType,
    );
  }
}

const _sentinel = Object();

class SettingsNotifier extends AsyncNotifier<AppSettings> {
  late SharedPreferences _prefs;

  @override
  Future<AppSettings> build() async {
    _prefs = await SharedPreferences.getInstance();
    return _load();
  }

  AppSettings _load() {
    final vaultPath = _prefs.getString(_kVaultPath);
    final themeModeIndex = _prefs.getInt(_kThemeMode) ?? 0;
    final viewType = _prefs.getString(_kViewType) ?? 'grid';
    return AppSettings(
      vaultPath: vaultPath,
      themeMode: ThemeMode.values[themeModeIndex],
      viewType: viewType,
    );
  }

  Future<void> setVaultPath(String path) async {
    await _prefs.setString(_kVaultPath, path);
    state = AsyncData(state.requireValue.copyWith(vaultPath: path));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setInt(_kThemeMode, mode.index);
    state = AsyncData(state.requireValue.copyWith(themeMode: mode));
  }

  Future<void> setViewType(String type) async {
    await _prefs.setString(_kViewType, type);
    state = AsyncData(state.requireValue.copyWith(viewType: type));
  }

  Future<void> clearVaultPath() async {
    await _prefs.remove(_kVaultPath);
    state = AsyncData(state.requireValue.copyWith(vaultPath: null));
  }
}

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);
