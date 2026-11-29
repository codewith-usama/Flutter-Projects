import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'hostname_validator.dart';

class ProbeFailure implements Exception {
  const ProbeFailure(this.category, this.message);
  final String category;
  final String message;
}

class DnsProbeResult {
  const DnsProbeResult(this.addresses, this.duration);
  final List<InternetAddress> addresses;
  final Duration duration;
}

class NetworkProbes {
  NetworkProbes({HttpClient? client}) : _client = client ?? HttpClient();

  final HttpClient _client;
  String? _cachedPublicIp;
  DateTime? _publicIpCachedAt;
  int? _publicIpGeneration;
  static final Uri _reachability = Uri.https(
    'connectivitycheck.gstatic.com',
    '/generate_204',
  );
  static final Uri _publicIp = Uri.https('api64.ipify.org');

  Future<Duration> checkReachability() async {
    final timer = Stopwatch()..start();
    HttpClientResponse response;
    try {
      final request = await _client
          .getUrl(_reachability)
          .timeout(const Duration(seconds: 4));
      request.followRedirects = false;
      response = await request.close().timeout(const Duration(seconds: 4));
      await response.drain<void>();
    } on TimeoutException {
      throw const ProbeFailure('timeout', 'Reachability check timed out.');
    } on SocketException {
      throw const ProbeFailure(
        'offline',
        'The internet endpoint could not be reached.',
      );
    }
    timer.stop();
    if (response.statusCode != HttpStatus.noContent) {
      throw ProbeFailure(
        'unexpectedResponse',
        'Endpoint returned HTTP ${response.statusCode}.',
      );
    }
    return timer.elapsed;
  }

  Future<String> publicIp({int? generation}) async {
    final cachedAt = _publicIpCachedAt;
    if (_cachedPublicIp != null &&
        cachedAt != null &&
        _publicIpGeneration == generation &&
        DateTime.now().difference(cachedAt) < const Duration(seconds: 30)) {
      return _cachedPublicIp!;
    }
    try {
      final request = await _client
          .getUrl(_publicIp)
          .timeout(const Duration(seconds: 4));
      final response = await request.close().timeout(
        const Duration(seconds: 4),
      );
      if (response.statusCode != HttpStatus.ok) {
        throw ProbeFailure(
          'unexpectedResponse',
          'Provider returned HTTP ${response.statusCode}.',
        );
      }
      final bytes = <int>[];
      await for (final chunk in response.timeout(const Duration(seconds: 4))) {
        bytes.addAll(chunk);
        if (bytes.length > 128) {
          throw const ProbeFailure(
            'invalidResponse',
            'Public IP response was too large.',
          );
        }
      }
      final value = parsePublicIpResponse(bytes);
      _cachedPublicIp = value;
      _publicIpCachedAt = DateTime.now();
      _publicIpGeneration = generation;
      return value;
    } on TimeoutException {
      throw const ProbeFailure('timeout', 'Public IP lookup timed out.');
    } on SocketException {
      throw const ProbeFailure(
        'offline',
        'Public IP provider could not be reached.',
      );
    }
  }

  Future<DnsProbeResult> resolve(String hostname) async {
    final timer = Stopwatch()..start();
    try {
      final values = await InternetAddress.lookup(
        hostname,
      ).timeout(const Duration(seconds: 5));
      timer.stop();
      final public = values.where(isPublicAddress).toSet().toList()
        ..sort((a, b) => a.address.compareTo(b.address));
      if (public.isEmpty) {
        throw const ProbeFailure(
          'privateAddress',
          'The hostname did not resolve to a public address.',
        );
      }
      return DnsProbeResult(public, timer.elapsed);
    } on TimeoutException {
      throw const ProbeFailure('timeout', 'DNS lookup timed out.');
    } on SocketException {
      throw const ProbeFailure('dns', 'The hostname could not be resolved.');
    }
  }

  Future<Duration> tcpLatency(String hostname, {int port = 443}) async {
    final resolved = await resolve(hostname);
    final address = resolved.addresses.first;
    final timer = Stopwatch()..start();
    try {
      final socket = await Socket.connect(
        address,
        port,
        timeout: const Duration(seconds: 4),
      );
      timer.stop();
      socket.destroy();
      return timer.elapsed;
    } on SocketException {
      throw const ProbeFailure('connection', 'TCP connection failed.');
    }
  }

  void close() => _client.close(force: true);
}

String parsePublicIpResponse(List<int> bytes) {
  if (bytes.length > 128) {
    throw const ProbeFailure(
      'invalidResponse',
      'Public IP response was too large.',
    );
  }
  String value;
  try {
    value = utf8.decode(bytes).trim();
  } on FormatException {
    throw const ProbeFailure(
      'invalidResponse',
      'Provider returned invalid text.',
    );
  }
  final address = InternetAddress.tryParse(value);
  if (address == null || !isPublicAddress(address)) {
    throw const ProbeFailure(
      'invalidResponse',
      'Provider returned an invalid public address.',
    );
  }
  return value;
}

final class LatencyTarget {
  const LatencyTarget(this.id, this.label, this.hostname);
  final String id;
  final String label;
  final String hostname;
}

const latencyTargets = [
  LatencyTarget('cloudflare', 'Cloudflare', 'one.one.one.one'),
  LatencyTarget('google', 'Google', 'dns.google'),
  LatencyTarget('github', 'GitHub', 'github.com'),
];

String latencyQuality(Duration duration) {
  final ms = duration.inMilliseconds;
  if (ms < 80) return 'Low';
  if (ms < 180) return 'Moderate';
  return 'High';
}
