import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../collections/collections_screen.dart';
import '../environments/environments_screen.dart';
import '../history/history_screen.dart';
import '../request/request_builder_screen.dart';
import '../settings/settings_screen.dart';
import '../workspace/workspace_controller.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  var _selectedIndex = 0;

  static const _destinations = <NavigationDestination>[
    NavigationDestination(
      icon: Icon(Icons.terminal_outlined),
      selectedIcon: Icon(Icons.terminal),
      label: 'Request',
    ),
    NavigationDestination(
      icon: Icon(Icons.history_outlined),
      selectedIcon: Icon(Icons.history),
      label: 'History',
    ),
    NavigationDestination(
      icon: Icon(Icons.folder_outlined),
      selectedIcon: Icon(Icons.folder),
      label: 'Saved',
    ),
    NavigationDestination(
      icon: Icon(Icons.data_object_outlined),
      selectedIcon: Icon(Icons.data_object),
      label: 'Environments',
    ),
    NavigationDestination(
      icon: Icon(Icons.settings_outlined),
      selectedIcon: Icon(Icons.settings),
      label: 'Settings',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final asyncWorkspace = ref.watch(workspaceProvider);
    return asyncWorkspace.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.space6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.storage_rounded, size: 48),
                  const SizedBox(height: AppTheme.space4),
                  Text(
                    'Local data could not be opened',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppTheme.space2),
                  const Text(
                    'HTTP Pocket could not initialize its private on-device storage.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppTheme.space4),
                  FilledButton.icon(
                    onPressed: () => ref.invalidate(workspaceProvider),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      data: (workspace) {
        final pages = <Widget>[
          RequestBuilderScreen(
            workspace: workspace,
            onOpenSettings: () => setState(() => _selectedIndex = 4),
          ),
          HistoryScreen(
            workspace: workspace,
            onOpenRequest: () => setState(() => _selectedIndex = 0),
          ),
          CollectionsScreen(
            workspace: workspace,
            onOpenRequest: () => setState(() => _selectedIndex = 0),
          ),
          EnvironmentsScreen(workspace: workspace),
          SettingsScreen(workspace: workspace),
        ];
        final isWide = MediaQuery.sizeOf(context).width >= 760;
        final content = IndexedStack(index: _selectedIndex, children: pages);
        return Scaffold(
          appBar: AppBar(
            titleSpacing: isWide ? AppTheme.space6 : AppTheme.space4,
            title: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.http_rounded),
                SizedBox(width: AppTheme.space2),
                Text('HTTP Pocket'),
              ],
            ),
            actions: [
              if (workspace.activeEnvironment != null)
                Padding(
                  padding: const EdgeInsets.only(right: AppTheme.space4),
                  child: Chip(
                    avatar: const Icon(Icons.data_object, size: 18),
                    label: Text(workspace.activeEnvironment!.name),
                  ),
                ),
            ],
          ),
          body: isWide
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _selectedIndex,
                      labelType: NavigationRailLabelType.all,
                      onDestinationSelected: (value) =>
                          setState(() => _selectedIndex = value),
                      destinations: [
                        for (final destination in _destinations)
                          NavigationRailDestination(
                            icon: destination.icon,
                            selectedIcon: destination.selectedIcon,
                            label: Text(destination.label),
                          ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: content),
                  ],
                )
              : content,
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (value) =>
                      setState(() => _selectedIndex = value),
                  destinations: _destinations,
                ),
        );
      },
    );
  }
}
