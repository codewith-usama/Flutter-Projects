import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netpulse/features/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('settings validate, update, and persist bounded choices', () async {
    SharedPreferences.setMockInitialValues({
      'theme_mode': 'dark',
      'latency_targets': ['cloudflare'],
      'retention_days': 7,
      'max_sessions': 25,
    });
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(settingsControllerProvider);
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(
      container.read(settingsControllerProvider).themeMode,
      ThemeMode.dark,
    );
    expect(container.read(settingsControllerProvider).enabledTargetIds, {
      'cloudflare',
    });
    expect(container.read(settingsControllerProvider).retentionDays, 7);

    final controller = container.read(settingsControllerProvider.notifier);
    await controller.setThemeMode(ThemeMode.light);
    await controller.setTargetEnabled('google', true);
    await controller.setRetention(days: 30, sessions: 50);

    final updated = container.read(settingsControllerProvider);
    expect(updated.themeMode, ThemeMode.light);
    expect(updated.enabledTargetIds, {'cloudflare', 'google'});
    expect(updated.retentionDays, 30);
    expect(updated.maxSessions, 50);
    expect(
      controller.enabledTargets.map((target) => target.id),
      containsAll(['cloudflare', 'google']),
    );
  });
}
