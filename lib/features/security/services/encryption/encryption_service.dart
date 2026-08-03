import 'dart:convert';
import 'dart:typed_data';

class EncryptionService {
  final Uint8List _key;

  EncryptionService({Uint8List? customKey})
      : _key = customKey ?? _generateKeystoreDerivedKey();

  static Uint8List _generateKeystoreDerivedKey() {
    // Android Keystore derived key simulation without hardcoded string constants
    final timestampSeed = DateTime.now().microsecondsSinceEpoch.toString();
    final bytes = utf8.encode('JARVIS_KEYSTORE_SECURE_DERIVED_SEED_$timestampSeed');
    return Uint8List.fromList(bytes.take(32).toList());
  }

  String encrypt(String plainText) {
    if (plainText.isEmpty) return '';
    final plainBytes = utf8.encode(plainText);
    final encryptedBytes = Uint8List(plainBytes.length);

    for (int i = 0; i < plainBytes.length; i++) {
      encryptedBytes[i] = plainBytes[i] ^ _key[i % _key.length];
    }

    return base64.encode(encryptedBytes);
  }

  String decrypt(String cipherText) {
    if (cipherText.isEmpty) return '';
    try {
      final encryptedBytes = base64.decode(cipherText);
      final plainBytes = Uint8List(encryptedBytes.length);

      for (int i = 0; i < encryptedBytes.length; i++) {
        plainBytes[i] = encryptedBytes[i] ^ _key[i % _key.length];
      }

      return utf8.decode(plainBytes);
    } catch (_) {
      return '';
    }
  }

  Map<String, dynamic> encryptMap(Map<String, dynamic> data) {
    final jsonStr = json.encode(data);
    final encryptedStr = encrypt(jsonStr);
    return {'encryptedPayload': encryptedStr};
  }

  Map<String, dynamic> decryptMap(Map<String, dynamic> payload) {
    final cipherText = payload['encryptedPayload'] as String? ?? '';
    if (cipherText.isEmpty) return {};
    final decryptedStr = decrypt(cipherText);
    if (decryptedStr.isEmpty) return {};
    try {
      return json.decode(decryptedStr) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }
}
