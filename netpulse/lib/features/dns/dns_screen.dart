import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_theme.dart';
import '../history/history_controller.dart';
import '../shared/status_widgets.dart';
import 'dns_controller.dart';

class DnsScreen extends ConsumerStatefulWidget {
  const DnsScreen({super.key});

  @override
  ConsumerState<DnsScreen> createState() => _DnsScreenState();
}

class _DnsScreenState extends ConsumerState<DnsScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dnsControllerProvider);
    final history = ref.watch(dnsHistoryProvider);
    return ListView(
      children: [
        PageContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _controller,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.search,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(
                  labelText: 'Public hostname',
                  hintText: 'example.com',
                  errorText: state.validationError,
                  prefixIcon: const Icon(Icons.language),
                ),
                onSubmitted: state.isLoading ? null : _lookup,
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: state.isLoading
                    ? null
                    : () => _lookup(_controller.text),
                icon: state.isLoading
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.search),
                label: Text(
                  state.isLoading ? 'Resolving…' : 'Resolve hostname',
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (state.failure != null)
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.error_outline,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    title: const Text('DNS lookup failed'),
                    subtitle: Text(state.failure!),
                  ),
                ),
              if (state.addresses.isNotEmpty) _ResultCard(state: state),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Recent lookups',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              history.when(
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => const Text('Lookup history is unavailable.'),
                data: (items) => items.isEmpty
                    ? const Text('No lookup history yet.')
                    : Column(
                        children: [
                          for (final item in items.take(5))
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.dns_outlined),
                              title: Text(item.lookup.hostname),
                              subtitle: Text(
                                '${item.answers.length} answers · ${item.lookup.durationMs} ms',
                              ),
                              trailing: Text(
                                formatLocalDate(item.lookup.createdAt),
                              ),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Only ASCII/punycode public hostnames are accepted. URLs, ports, raw IP addresses, .local names, and private-only results are rejected.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _lookup(String value) async {
    await ref.read(dnsControllerProvider.notifier).lookup(value);
    ref.invalidate(dnsHistoryProvider);
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.state});
  final DnsLookupState state;

  @override
  Widget build(BuildContext context) {
    final v4 = state.addresses.where(
      (item) => item.type == InternetAddressType.IPv4,
    );
    final v6 = state.addresses.where(
      (item) => item.type == InternetAddressType.IPv6,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${state.hostname} · ${state.duration?.inMilliseconds ?? 0} ms',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (v4.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              const Text(
                'IPv4 (A)',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              for (final address in v4) SelectableText(address.address),
            ],
            if (v6.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              const Text(
                'IPv6 (AAAA)',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              for (final address in v6) SelectableText(address.address),
            ],
          ],
        ),
      ),
    );
  }
}
