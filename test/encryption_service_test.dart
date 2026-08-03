import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/security/services/encryption/encryption_service.dart';

void main() {
  late EncryptionService encryptionService;

  setUp(() {
    encryptionService = EncryptionService();
  });

  test('encrypt and decrypt plain string payload', () {
    const plainText = 'JARVIS_CONFIDENTIAL_USER_PREFERENCE';
    final cipher = encryptionService.encrypt(plainText);
    expect(cipher, isNotEmpty);
    expect(cipher, isNot(equals(plainText)));

    final decrypted = encryptionService.decrypt(cipher);
    expect(decrypted, equals(plainText));
  });

  test('encryptMap and decryptMap serialize complex payload', () {
    final originalMap = {
      'user_id': 'usr_9988',
      'api_key': 'secret_token_123',
      'enabled': true,
    };

    final encrypted = encryptionService.encryptMap(originalMap);
    expect(encrypted.containsKey('encryptedPayload'), isTrue);

    final decrypted = encryptionService.decryptMap(encrypted);
    expect(decrypted, equals(originalMap));
  });

  test('decrypt returns empty string on invalid ciphertext', () {
    final result = encryptionService.decrypt('!!!INVALID_BASE64!!!');
    expect(result, isEmpty);
  });
}
