import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.defaultReminderOffsets = const [30, 7, 1, 0],
  });

  final ThemeMode themeMode;
  final List<int> defaultReminderOffsets;

  AppSettings copyWith({
    ThemeMode? themeMode,
    List<int>? defaultReminderOffsets,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    defaultReminderOffsets:
        defaultReminderOffsets ?? this.defaultReminderOffsets,
  );
}

final class SettingsController extends Notifier<AppSettings> {
  final _preferences = SharedPreferencesAsync();

  @override
  AppSettings build() {
    Future<void>.microtask(_load);
    return const AppSettings();
  }

  Future<void> _load() async {
    final storedTheme = await _preferences.getString('theme_mode');
    final storedOffsets = await _preferences.getStringList('default_reminders');
    state = AppSettings(
      themeMode: ThemeMode.values.firstWhere(
        (mode) => mode.name == storedTheme,
        orElse: () => ThemeMode.system,
      ),
      defaultReminderOffsets:
          storedOffsets
              ?.map(int.tryParse)
              .whereType<int>()
              .where((value) => value >= 0)
              .toList() ??
          const [30, 7, 1, 0],
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _preferences.setString('theme_mode', mode.name);
  }

  Future<void> setDefaultReminders(List<int> offsets) async {
    final unique = offsets.toSet().toList()..sort((a, b) => b.compareTo(a));
    state = state.copyWith(defaultReminderOffsets: unique);
    await _preferences.setStringList(
      'default_reminders',
      unique.map((value) => '$value').toList(),
    );
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);
