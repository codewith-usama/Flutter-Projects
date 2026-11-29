import 'dart:math';

final class IdGenerator {
  IdGenerator({Random? random}) : _random = random ?? Random.secure();

  final Random _random;

  String next([String prefix = 'id']) {
    final time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final entropy = List.generate(
      3,
      (_) => _random.nextInt(1 << 30).toRadixString(36),
    ).join();
    return '${prefix}_$time$entropy';
  }
}
