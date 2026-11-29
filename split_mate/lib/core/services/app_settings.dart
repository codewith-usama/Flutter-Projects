import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final settingsProvider = AsyncNotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

final class AppSettings {
  const AppSettings({required this.themeMode, required this.defaultCurrency});

  static const defaults = AppSettings(
    themeMode: ThemeMode.system,
    defaultCurrency: 'PKR',
  );

  final ThemeMode themeMode;
  final String defaultCurrency;

  AppSettings copyWith({ThemeMode? themeMode, String? defaultCurrency}) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      defaultCurrency: defaultCurrency ?? this.defaultCurrency,
    );
  }
}

final class SettingsController extends AsyncNotifier<AppSettings> {
  static const _themeKey = 'theme_mode';
  static const _currencyKey = 'default_currency';

  @override
  Future<AppSettings> build() async {
    final preferences = await SharedPreferences.getInstance();
    final themeName = preferences.getString(_themeKey);
    return AppSettings(
      themeMode: ThemeMode.values.firstWhere(
        (mode) => mode.name == themeName,
        orElse: () => ThemeMode.system,
      ),
      defaultCurrency: preferences.getString(_currencyKey) ?? 'PKR',
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final current = state.value ?? AppSettings.defaults;
    state = AsyncData(current.copyWith(themeMode: mode));
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_themeKey, mode.name);
  }

  Future<void> setDefaultCurrency(String currencyCode) async {
    final current = state.value ?? AppSettings.defaults;
    state = AsyncData(current.copyWith(defaultCurrency: currencyCode));
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_currencyKey, currencyCode);
  }
}
