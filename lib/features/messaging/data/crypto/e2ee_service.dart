import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:nexora_app/core/storage/hive_storage.dart';
import 'package:nexora_app/core/storage/secure_storage.dart';

/// Handles all E2EE cryptographic operations using the Signal Protocol.
/// Private keys NEVER leave the device.
/// deriveSessionKey / encryptMessage / decryptMessage are stubs — completed in Phase 10.
class E2eeService {
  E2eeService({required SecureStorage storage}) : _storage = storage;

  final SecureStorage _storage;

  static const _identityPublicKey = 'e2ee_identity_public_key';
  static const _identityPrivateKey = 'e2ee_identity_private_key';
  static const _signedPrePublicKey = 'e2ee_signed_pre_public_key';
  static const _signedPrePrivateKey = 'e2ee_signed_pre_private_key';
  static const _oneTimePreKeysPrefix = 'e2ee_otk_';
  static const _oneTimePreKeysIndexList = 'e2ee_otk_indices';
  static const _oneTimePreKeysCounter = 'e2ee_otk_counter';

  final _x25519 = X25519();

  // ── Key Generation ──────────────────────────────────────────────────────────

  /// Generates a new X25519 key pair.
  Future<SimpleKeyPair> generateKeyPair() => _x25519.newKeyPair();

  /// Saves the identity key pair to secure storage.
  Future<void> saveIdentityKeyPair(SimpleKeyPair pair) async {
    final publicKey = await pair.extractPublicKey();
    final privateBytes = await pair.extractPrivateKeyBytes();
    await Future.wait([
      _storage.write(
          key: _identityPublicKey,
          value: base64Encode(publicKey.bytes)),
      _storage.write(
          key: _identityPrivateKey,
          value: base64Encode(privateBytes)),
    ]);
  }

  /// Loads the identity key pair from secure storage. Returns null if not found.
  Future<SimpleKeyPair?> loadIdentityKeyPair() async {
    final publicB64 = await _storage.read(key: _identityPublicKey);
    final privateB64 = await _storage.read(key: _identityPrivateKey);
    if (publicB64 == null || privateB64 == null) return null;

    final privateBytes = base64Decode(privateB64);
    final publicBytes = base64Decode(publicB64);
    return SimpleKeyPairData(
      privateBytes,
      publicKey: SimplePublicKey(publicBytes, type: KeyPairType.x25519),
      type: KeyPairType.x25519,
    );
  }

  /// Returns the identity public key bytes (to upload to server).
  Future<List<int>?> getIdentityPublicKeyBytes() async {
    final b64 = await _storage.read(key: _identityPublicKey);
    if (b64 == null) return null;
    return base64Decode(b64);
  }

  // ── Signed PreKey ────────────────────────────────────────────────────────────

  /// Generates and stores a new signed pre-key.
  Future<SimpleKeyPair> generateSignedPreKey() async {
    final pair = await _x25519.newKeyPair();
    final publicKey = await pair.extractPublicKey();
    final privateBytes = await pair.extractPrivateKeyBytes();
    await Future.wait([
      _storage.write(
          key: _signedPrePublicKey,
          value: base64Encode(publicKey.bytes)),
      _storage.write(
          key: _signedPrePrivateKey,
          value: base64Encode(privateBytes)),
    ]);
    return pair;
  }

  /// Returns the signed pre-key public key bytes.
  Future<List<int>?> getSignedPreKeyPublicBytes() async {
    final b64 = await _storage.read(key: _signedPrePublicKey);
    if (b64 == null) return null;
    return base64Decode(b64);
  }

  /// Rotates signed pre-key (called every 7 days or on demand).
  Future<SimpleKeyPair> rotateSignedPreKey() => generateSignedPreKey();

  // ── One-Time PreKeys ─────────────────────────────────────────────────────────

  /// Generates [count] one-time pre-keys and stores them.
  Future<List<List<int>>> generateOneTimePreKeys(int count) async {
    final publicKeysList = <List<int>>[];
    
    final counterStr = await _storage.read(key: _oneTimePreKeysCounter);
    int currentCounter = int.tryParse(counterStr ?? '0') ?? 0;
    
    final indexListStr = await _storage.read(key: _oneTimePreKeysIndexList);
    List<int> activeIndices = indexListStr?.split(',').where((e) => e.isNotEmpty).map((e) => int.parse(e)).toList() ?? [];

    for (var i = 0; i < count; i++) {
      final pair = await _x25519.newKeyPair();
      final publicKey = await pair.extractPublicKey();
      final privateBytes = await pair.extractPrivateKeyBytes();
      
      final index = currentCounter++;
      activeIndices.add(index);

      await Future.wait([
        _storage.write(
            key: '${_oneTimePreKeysPrefix}pub_$index',
            value: base64Encode(publicKey.bytes)),
        _storage.write(
            key: '${_oneTimePreKeysPrefix}prv_$index',
            value: base64Encode(privateBytes)),
      ]);
      publicKeysList.add(publicKey.bytes);
    }

    await Future.wait([
      _storage.write(key: _oneTimePreKeysCounter, value: currentCounter.toString()),
      _storage.write(key: _oneTimePreKeysIndexList, value: activeIndices.join(',')),
    ]);
    
    return publicKeysList;
  }

  /// Consumes a one-time pre-key.
  Future<void> consumeOneTimePreKey(int index) async {
    final indexListStr = await _storage.read(key: _oneTimePreKeysIndexList);
    if (indexListStr != null) {
      final activeIndices = indexListStr.split(',').where((e) => e.isNotEmpty).map((e) => int.parse(e)).toList();
      if (activeIndices.remove(index)) {
        await _storage.write(key: _oneTimePreKeysIndexList, value: activeIndices.join(','));
      }
    }
    await Future.wait([
      _storage.delete(key: '${_oneTimePreKeysPrefix}pub_$index'),
      _storage.delete(key: '${_oneTimePreKeysPrefix}prv_$index'),
    ]);
  }

  /// Returns remaining one-time pre-key count (approximation from storage).
  Future<int> getPreKeyCount() async {
    final indexListStr = await _storage.read(key: _oneTimePreKeysIndexList);
    if (indexListStr == null || indexListStr.isEmpty) return 0;
    return indexListStr.split(',').where((e) => e.isNotEmpty).length;
  }

  // ── Session (Stubs — completed in Phase 10) ──────────────────────────────────

  /// X3DH key agreement. STUB — completed in Phase 10.
  Future<Uint8List> deriveSessionKey(Map<String, dynamic> bundle) async {
    throw UnimplementedError('deriveSessionKey — implemented in Phase 10');
  }

  /// AES-256-GCM encrypt. STUB — completed in Phase 10.
  Future<String> encryptMessage(String plaintext, String recipientId) async {
    throw UnimplementedError('encryptMessage — implemented in Phase 10');
  }

  /// AES-256-GCM decrypt. STUB — completed in Phase 10.
  Future<String> decryptMessage(String ciphertext, String senderId) async {
    throw UnimplementedError('decryptMessage — implemented in Phase 10');
  }

  // ── Session Box (Hive) ───────────────────────────────────────────────────────

  Future<void> saveSessionKey(String recipientId, String base64Key) {
    return HiveStorage.sessionBox.put(recipientId, base64Key);
  }

  String? loadSessionKey(String recipientId) {
    return HiveStorage.sessionBox.get(recipientId) as String?;
  }
}
