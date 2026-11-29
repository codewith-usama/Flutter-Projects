import 'dart:convert';

class AuthHeader {
  const AuthHeader._();

  static String bearer(String token) => 'Bearer ${token.trim()}';

  static String basic(String username, String password) {
    final credentials = base64Encode(utf8.encode('$username:$password'));
    return 'Basic $credentials';
  }
}
