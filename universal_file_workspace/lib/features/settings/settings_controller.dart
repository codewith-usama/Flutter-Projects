import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencies.dart';
import '../../persistence/repositories/settings_repository.dart';

final settingsControllerProvider =
    AsyncNotifierProvider<SettingsController, AppSettings>(
      SettingsController.new,
    );

final class SettingsController extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() => ref.read(settingsRepositoryProvider).load();

  Future<void> persist(AppSettings value) async {
    state = AsyncData(value);
    await ref.read(settingsRepositoryProvider).save(value);
  }

  Future<void> setTheme(ThemeMode mode) async {
    final current = state.value ?? const AppSettings();
    await persist(current.copyWith(themeMode: mode.name));
  }

  Future<void> setImageFormat(String format) async {
    final current = state.value ?? const AppSettings();
    await persist(current.copyWith(defaultImageFormat: format));
  }

  Future<void> setImageQuality(int quality) async {
    final current = state.value ?? const AppSettings();
    await persist(current.copyWith(defaultImageQuality: quality.clamp(1, 100)));
  }

  Future<void> setPdfPageSize(String pageSize) async {
    final current = state.value ?? const AppSettings();
    await persist(current.copyWith(defaultPdfPageSize: pageSize));
  }

  Future<void> setHistoryRetention(int days) async {
    final current = state.value ?? const AppSettings();
    await persist(current.copyWith(historyRetentionDays: days));
    await ref
        .read(operationHistoryRepositoryProvider)
        .prune(Duration(days: days));
  }
}

ThemeMode themeModeFrom(String value) => ThemeMode.values.firstWhere(
  (mode) => mode.name == value,
  orElse: () => ThemeMode.system,
);
