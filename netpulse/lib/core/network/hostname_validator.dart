import 'dart:io';

class HostnameValidator {
  const HostnameValidator();

  String? validate(String input) {
    final value = input.trim().toLowerCase();
    if (value.isEmpty) return 'Enter a hostname.';
    if (value != input || value.contains(RegExp(r'\s'))) {
      return 'Whitespace is not allowed.';
    }
    if (value.contains('://') ||
        value.contains('/') ||
        value.contains('?') ||
        value.contains('#')) {
      return 'Enter only a hostname, without a scheme or path.';
    }
    if (value.contains(':') || InternetAddress.tryParse(value) != null) {
      return 'IP addresses and ports are not supported.';
    }
    if (!value.contains('.')) {
      return 'Enter a public hostname with at least one dot.';
    }
    if (value.endsWith('.local')) return '.local hostnames are not supported.';
    if (value.length > 253) return 'Hostname is too long.';
    final label = RegExp(r'^(?!-)[a-z0-9-]{1,63}(?<!-)$');
    if (!value.split('.').every(label.hasMatch)) {
      return 'Use a valid ASCII or punycode hostname.';
    }
    return null;
  }
}

bool isPublicAddress(InternetAddress address) {
  if (address.isLoopback || address.isLinkLocal || address.isMulticast) {
    return false;
  }
  final bytes = address.rawAddress;
  if (address.type == InternetAddressType.IPv4) {
    final a = bytes[0];
    final b = bytes[1];
    return !(a == 0 ||
        a == 10 ||
        a == 127 ||
        (a == 100 && b >= 64 && b <= 127) ||
        (a == 169 && b == 254) ||
        (a == 172 && b >= 16 && b <= 31) ||
        (a == 192 && b == 0) ||
        (a == 192 && b == 168) ||
        (a == 198 && (b == 18 || b == 19)) ||
        a >= 224);
  }
  final allZero = bytes.every((byte) => byte == 0);
  final uniqueLocal = (bytes[0] & 0xfe) == 0xfc;
  final documentation =
      bytes[0] == 0x20 &&
      bytes[1] == 0x01 &&
      bytes[2] == 0x0d &&
      bytes[3] == 0xb8;
  return !allZero && !uniqueLocal && !documentation;
}
