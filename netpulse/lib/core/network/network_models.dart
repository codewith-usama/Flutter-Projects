enum NetworkTransport { offline, wifi, cellular, ethernet, vpn, other, unknown }

class NetworkSnapshot {
  const NetworkSnapshot({
    required this.generation,
    required this.transports,
    required this.localAddresses,
    required this.dnsServers,
    required this.hasInternetCapability,
    required this.isValidated,
  });

  factory NetworkSnapshot.offline({int generation = 0}) => NetworkSnapshot(
    generation: generation,
    transports: const {NetworkTransport.offline},
    localAddresses: const [],
    dnsServers: const [],
    hasInternetCapability: false,
    isValidated: false,
  );

  factory NetworkSnapshot.fromMap(Map<Object?, Object?> map) {
    final transports = (map['transports'] as List<Object?>? ?? const [])
        .map(
          (value) => NetworkTransport.values.firstWhere(
            (item) => item.name == value,
            orElse: () => NetworkTransport.unknown,
          ),
        )
        .toSet();
    return NetworkSnapshot(
      generation: map['generation'] as int? ?? 0,
      transports: transports.isEmpty ? {NetworkTransport.offline} : transports,
      localAddresses: List<String>.from(
        map['localAddresses'] as List? ?? const [],
      ),
      dnsServers: List<String>.from(map['dnsServers'] as List? ?? const []),
      hasInternetCapability: map['hasInternetCapability'] as bool? ?? false,
      isValidated: map['isValidated'] as bool? ?? false,
    );
  }

  final int generation;
  final Set<NetworkTransport> transports;
  final List<String> localAddresses;
  final List<String> dnsServers;
  final bool hasInternetCapability;
  final bool isValidated;

  bool get isOffline => transports.contains(NetworkTransport.offline);

  NetworkTransport get primaryTransport {
    const order = [
      NetworkTransport.vpn,
      NetworkTransport.ethernet,
      NetworkTransport.wifi,
      NetworkTransport.cellular,
      NetworkTransport.other,
      NetworkTransport.unknown,
      NetworkTransport.offline,
    ];
    return order.firstWhere(transports.contains);
  }
}

enum CheckType { network, reachability, dns, publicIp, latency }

enum CheckOutcome { pending, running, success, warning, failure, stale }

class DiagnosticCheck {
  const DiagnosticCheck({
    required this.id,
    required this.type,
    required this.label,
    this.outcome = CheckOutcome.pending,
    this.detail,
    this.latency,
    this.errorCategory,
  });

  final String id;
  final CheckType type;
  final String label;
  final CheckOutcome outcome;
  final String? detail;
  final Duration? latency;
  final String? errorCategory;

  DiagnosticCheck copyWith({
    CheckOutcome? outcome,
    String? detail,
    Duration? latency,
    String? errorCategory,
  }) => DiagnosticCheck(
    id: id,
    type: type,
    label: label,
    outcome: outcome ?? this.outcome,
    detail: detail ?? this.detail,
    latency: latency ?? this.latency,
    errorCategory: errorCategory ?? this.errorCategory,
  );
}

enum HealthSummary {
  offline('Offline'),
  unreachable('Internet unreachable'),
  dnsIssue('DNS issue'),
  highLatency('High latency'),
  partialFailures('Partial failures'),
  healthy('Connection appears healthy'),
  networkChanged('Network changed during diagnostic');

  const HealthSummary(this.label);
  final String label;
}

class DiagnosticState {
  const DiagnosticState({
    this.isRunning = false,
    this.runId,
    this.generation,
    this.startedAt,
    this.checks = const [],
    this.summary,
  });

  final bool isRunning;
  final String? runId;
  final int? generation;
  final DateTime? startedAt;
  final List<DiagnosticCheck> checks;
  final HealthSummary? summary;

  DiagnosticState copyWith({
    bool? isRunning,
    String? runId,
    int? generation,
    DateTime? startedAt,
    List<DiagnosticCheck>? checks,
    HealthSummary? summary,
  }) => DiagnosticState(
    isRunning: isRunning ?? this.isRunning,
    runId: runId ?? this.runId,
    generation: generation ?? this.generation,
    startedAt: startedAt ?? this.startedAt,
    checks: checks ?? this.checks,
    summary: summary ?? this.summary,
  );
}
