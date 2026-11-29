import 'package:device_scope/app/app_theme.dart';
import 'package:device_scope/app/device_scope_shell.dart';
import 'package:device_scope/features/settings/application/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeviceScopeApp extends ConsumerWidget {
  const DeviceScopeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: 'DeviceScope',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      home: const DeviceScopeShell(),
    );
  }
}
