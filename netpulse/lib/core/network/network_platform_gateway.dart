import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'network_models.dart';

abstract interface class NetworkPlatformGateway {
  Future<NetworkSnapshot> current();
  Stream<NetworkSnapshot> watch();
}

class MethodChannelNetworkGateway implements NetworkPlatformGateway {
  const MethodChannelNetworkGateway();

  static const _methods = MethodChannel('dev.netpulse/network');
  static const _events = EventChannel('dev.netpulse/network_events');

  @override
  Future<NetworkSnapshot> current() async {
    try {
      final value = await _methods.invokeMapMethod<Object?, Object?>(
        'getSnapshot',
      );
      return NetworkSnapshot.fromMap(value ?? const {});
    } on MissingPluginException {
      return NetworkSnapshot.offline();
    }
  }

  @override
  Stream<NetworkSnapshot> watch() => _events
      .receiveBroadcastStream()
      .map(
        (event) =>
            NetworkSnapshot.fromMap(Map<Object?, Object?>.from(event as Map)),
      )
      .handleError((Object _) {});
}

final networkGatewayProvider = Provider<NetworkPlatformGateway>(
  (ref) => const MethodChannelNetworkGateway(),
);

final networkSnapshotsProvider = StreamProvider<NetworkSnapshot>((ref) async* {
  final gateway = ref.watch(networkGatewayProvider);
  yield await gateway.current();
  yield* gateway.watch();
});
