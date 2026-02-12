import 'package:crypto/crypto.dart';

class SecurityUtils {
  static void validateToken(String token) {
    // Implement token validation logic
  }

  static String generateChecksum(String data) {
    final bytes = utf8.encode(data);
    final checksum = sha256.convert(bytes).toString();
    return checksum;
  }
}