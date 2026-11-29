import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_theme.dart';
import '../../data/database/app_database.dart';
import '../shared/status_widgets.dart';
import 'history_controller.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(diagnosticHistoryProvider);
    return PageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Recent diagnostic sessions',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              TextButton.icon(
                onPressed: history.value?.isEmpty ?? true
                    ? null
                    : () => _confirmClear(context, ref),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Clear'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: history.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('History could not be loaded.'),
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedButton(
                      onPressed: () =>
                          ref.invalidate(diagnosticHistoryProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              data: (sessions) => sessions.isEmpty
                  ? const Center(
                      child: Text('Completed diagnostics will appear here.'),
                    )
                  : ListView.separated(
                      itemCount: sessions.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final item = sessions[index];
                        final latencies = item.checks
                            .where((check) => check.latencyMs != null)
                            .map((check) => check.latencyMs!)
                            .toList();
                        return Card(
                          child: ListTile(
                            leading: Icon(_summaryIcon(item.session.summary)),
                            title: Text(_summaryLabel(item.session.summary)),
                            subtitle: Text(
                              '${formatLocalDate(item.session.startedAt)} · ${item.session.transport}${latencies.isEmpty ? '' : ' · ${_median(latencies)} ms median'}',
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => HistoryDetailScreen(item: item),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear diagnostic history?'),
        content: const Text(
          'This permanently removes saved sessions and their check results from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear history'),
          ),
        ],
      ),
    );
    if (confirmed == true) await clearDiagnosticHistory(ref);
  }
}

class HistoryDetailScreen extends StatelessWidget {
  const HistoryDetailScreen({required this.item, super.key});
  final SessionWithChecks item;

  @override
  Widget build(BuildContext context) {
    final latencyChecks = item.checks
        .where((check) => check.latencyMs != null)
        .toList();
    final values = latencyChecks.map((check) => check.latencyMs!).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Diagnostic detail')),
      body: ListView(
        children: [
          PageContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _summaryLabel(item.session.summary),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Text(
                  '${formatLocalDate(item.session.startedAt)} · ${item.session.transport}',
                ),
                if (values.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'TCP latency',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    height: 180,
                    child: Semantics(
                      label:
                          'TCP latency chart. Minimum ${values.reduce((a, b) => a < b ? a : b)} milliseconds, median ${_median(values)} milliseconds, maximum ${values.reduce((a, b) => a > b ? a : b)} milliseconds.',
                      child: ExcludeSemantics(
                        child: LineChart(
                          LineChartData(
                            minY: 0,
                            gridData: const FlGridData(show: true),
                            titlesData: const FlTitlesData(
                              topTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                spots: [
                                  for (var i = 0; i < values.length; i++)
                                    FlSpot(i.toDouble(), values[i].toDouble()),
                                ],
                                isCurved: false,
                                barWidth: 3,
                                dotData: const FlDotData(show: true),
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Text(
                    'Min ${values.reduce((a, b) => a < b ? a : b)} ms · Median ${_median(values)} ms · Max ${values.reduce((a, b) => a > b ? a : b)} ms',
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      children: [
                        for (final check in item.checks)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              check.outcome == 'success'
                                  ? Icons.check_circle_outline
                                  : Icons.info_outline,
                            ),
                            title: Text(check.label),
                            subtitle: Text(
                              check.errorCategory ?? check.outcome,
                            ),
                            trailing: check.latencyMs == null
                                ? null
                                : Text('${check.latencyMs} ms'),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'Historical records intentionally exclude public IP, local IP, DNS-server addresses, and raw error text.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

int _median(List<int> values) {
  final sorted = [...values]..sort();
  return sorted[sorted.length ~/ 2];
}

String _summaryLabel(String value) => switch (value) {
  'offline' => 'Offline',
  'unreachable' => 'Internet unreachable',
  'dnsIssue' => 'DNS issue',
  'highLatency' => 'High latency',
  'partialFailures' => 'Partial failures',
  'healthy' => 'Connection appears healthy',
  'networkChanged' => 'Network changed during diagnostic',
  _ => value,
};

IconData _summaryIcon(String value) => switch (value) {
  'healthy' => Icons.check_circle_outline,
  'highLatency' => Icons.warning_amber_rounded,
  'networkChanged' => Icons.change_circle_outlined,
  _ => Icons.error_outline,
};
