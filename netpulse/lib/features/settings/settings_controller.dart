import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/network_probes.dart';

class SettingsState {
  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.enabledTargetIds = const {'cloudflare', 'google', 'github'},
    this.retentionDays = 30,
    this.maxSessions = 100,
  });

  final ThemeMode themeMode;
  final Set<String> enabledTargetIds;
  final int retentionDays;
  final int maxSessions;

  SettingsState copyWith({
    ThemeMode? themeMode,
    Set<String>? enabledTargetIds,
    int? retentionDays,
    int? maxSessions,
  }) => SettingsState(
    themeMode: themeMode ?? this.themeMode,
    enabledTargetIds: enabledTargetIds ?? this.enabledTargetIds,
    retentionDays: retentionDays ?? this.retentionDays,
    maxSessions: maxSessions ?? this.maxSessions,
  );
}

class SettingsController extends Notifier<SettingsState> {
  static const _themeKey = 'theme_mode';
  static const _targetsKey = 'latency_targets';
  static const _retentionDaysKey = 'retention_days';
  static const _maxSessionsKey = 'max_sessions';

  @override
  SettingsState build() {
    unawaited(_load());
    return const SettingsState();
  }

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    final themeName = preferences.getString(_themeKey);
    final targetIds = preferences.getStringList(_targetsKey);
    final validTargets = latencyTargets.map((target) => target.id).toSet();
    final storedTargets = targetIds?.toSet().intersection(validTargets);
    final storedDays = preferences.getInt(_retentionDaysKey);
    final storedSessions = preferences.getInt(_maxSessionsKey);
    state = state.copyWith(
      themeMode:
          ThemeMode.values
              .where((value) => value.name == themeName)
              .firstOrNull ??
          ThemeMode.system,
      enabledTargetIds: storedTargets == null || storedTargets.isEmpty
          ? validTargets
          : storedTargets,
      retentionDays: const {7, 30, 90}.contains(storedDays) ? storedDays : 30,
      maxSessions: const {25, 50, 100}.contains(storedSessions)
          ? storedSessions
          : 100,
    );
  }

  Future<void> setRetention({required int days, required int sessions}) async {
    if (!const {7, 30, 90}.contains(days) ||
        !const {25, 50, 100}.contains(sessions)) {
      return;
    }
    state = state.copyWith(retentionDays: days, maxSessions: sessions);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_retentionDaysKey, days);
    await preferences.setInt(_maxSessionsKey, sessions);
  }

  Future<void> setThemeMode(ThemeMode value) async {
    state = state.copyWith(themeMode: value);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_themeKey, value.name);
  }

  Future<void> setTargetEnabled(String id, bool enabled) async {
    final updated = {...state.enabledTargetIds};
    if (enabled) {
      updated.add(id);
    } else if (updated.length > 1) {
      updated.remove(id);
    }
    state = state.copyWith(enabledTargetIds: updated);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(_targetsKey, updated.toList()..sort());
  }

  List<LatencyTarget> get enabledTargets => latencyTargets
      .where((target) => state.enabledTargetIds.contains(target.id))
      .toList();
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, SettingsState>(SettingsController.new);
