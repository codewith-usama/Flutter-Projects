import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/hostname_validator.dart';
import '../../core/network/network_probes.dart';
import '../../data/providers.dart';
import '../diagnostic/diagnostic_controller.dart';

class DnsLookupState {
  const DnsLookupState({
    this.isLoading = false,
    this.hostname,
    this.addresses = const [],
    this.duration,
    this.validationError,
    this.failure,
  });

  final bool isLoading;
  final String? hostname;
  final List<InternetAddress> addresses;
  final Duration? duration;
  final String? validationError;
  final String? failure;
}

class DnsController extends Notifier<DnsLookupState> {
  @override
  DnsLookupState build() => const DnsLookupState();

  Future<void> lookup(String input) async {
    final validation = const HostnameValidator().validate(input);
    if (validation != null) {
      state = DnsLookupState(validationError: validation);
      return;
    }
    final hostname = input.toLowerCase();
    state = DnsLookupState(isLoading: true, hostname: hostname);
    final startedAt = DateTime.now().toUtc();
    try {
      final result = await ref.read(networkProbesProvider).resolve(hostname);
      state = DnsLookupState(
        hostname: hostname,
        addresses: result.addresses,
        duration: result.duration,
      );
      await ref
          .read(databaseProvider)
          .saveDnsLookup(
            hostname: hostname,
            createdAt: startedAt,
            durationMs: result.duration.inMilliseconds,
            outcome: 'success',
            addresses: result.addresses.map((item) => item.address).toList(),
          );
    } on ProbeFailure catch (failure) {
      state = DnsLookupState(hostname: hostname, failure: failure.message);
      await ref
          .read(databaseProvider)
          .saveDnsLookup(
            hostname: hostname,
            createdAt: startedAt,
            durationMs: DateTime.now()
                .toUtc()
                .difference(startedAt)
                .inMilliseconds,
            outcome: 'failure',
            errorCategory: failure.category,
            addresses: const [],
          );
    } catch (_) {
      state = DnsLookupState(
        hostname: hostname,
        failure: 'The lookup could not be completed.',
      );
    }
  }
}

final dnsControllerProvider = NotifierProvider<DnsController, DnsLookupState>(
  DnsController.new,
);
