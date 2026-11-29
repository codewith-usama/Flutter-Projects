import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/http/models.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_screen.dart';
import 'features/workspace/workspace_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const ProviderScope(child: HttpPocketApp()));
}

class HttpPocketApp extends ConsumerWidget {
  const HttpPocketApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspace = ref.watch(workspaceProvider);
    final preference = workspace.when(
      data: (value) => value.settings.theme,
      error: (_, _) => AppThemePreference.system,
      loading: () => AppThemePreference.system,
    );
    final themeMode = switch (preference) {
      AppThemePreference.system => ThemeMode.system,
      AppThemePreference.light => ThemeMode.light,
      AppThemePreference.dark => ThemeMode.dark,
    };
    return MaterialApp(
      title: 'HTTP Pocket',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: const HomeScreen(),
    );
  }
}
