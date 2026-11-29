import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_theme.dart';
import '../shared/status_widgets.dart';
import 'diagnostic_controller.dart';

class DiagnosticScreen extends ConsumerWidget {
  const DiagnosticScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(diagnosticControllerProvider);
    return ListView(
      children: [
        PageContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Checks appear as they finish. A network switch makes in-flight results stale instead of mixing two networks.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              if (state.summary != null)
                Card(
                  color: state.summary!.name == 'healthy'
                      ? Colors.green.withValues(alpha: 0.12)
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: ListTile(
                    leading: Icon(
                      state.summary!.name == 'healthy'
                          ? Icons.check_circle_outline
                          : Icons.info_outline,
                    ),
                    title: Text(
                      state.summary!.label,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text(
                      'This result describes the checks below; it is not a bandwidth test.',
                    ),
                  ),
                ),
              if (state.checks.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Column(
                      children: [
                        for (final check in state.checks)
                          DiagnosticStatusRow(check: check),
                      ],
                    ),
                  ),
                ),
              ] else
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      children: [
                        Icon(Icons.monitor_heart_outlined, size: 48),
                        SizedBox(height: AppSpacing.md),
                        Text(
                          'Run a diagnostic to check the network, internet, DNS, public IP, and TCP connection latency.',
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: state.isRunning
                    ? null
                    : () =>
                          ref.read(diagnosticControllerProvider.notifier).run(),
                icon: state.isRunning
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.play_arrow),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    state.isRunning ? 'Diagnostic running' : 'Run diagnostic',
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'TCP latency measures connection establishment to curated public services on port 443. It differs from ICMP ping and does not measure download speed.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
