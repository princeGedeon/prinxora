import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../features/assistant/models/assistant_models.dart';

abstract interface class AiSecretStore {
  Future<String?> read(String profileId, AiConfiguration configuration);
  Future<void> write(
    String profileId,
    AiConfiguration configuration,
    String key,
  );
  Future<void> deleteProfileKeys(String profileId);
}

/// No plain-text fallback. Secrets are bound to profile, provider AND endpoint.
class SecureAiSecretStore implements AiSecretStore {
  const SecureAiSecretStore();
  // Private legacy Keychain avoids macOS sharing/provisioning requirements.
  // No shared access group is used; iOS still uses its private app Keychain.
  static const _storage = FlutterSecureStorage(
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );
  String _id(String profile, AiProvider provider) =>
      'prinxora.ai.$profile.${provider.name}';
  @override
  Future<String?> read(String profileId, AiConfiguration configuration) async {
    final raw = await _storage.read(
      key: _id(profileId, configuration.provider),
    );
    if (raw == null) {
      return null;
    }
    final value = jsonDecode(raw) as Map<String, dynamic>;
    return value['endpoint'] == configuration.canonicalEndpoint
        ? value['key'] as String?
        : null;
  }

  @override
  Future<void> write(
    String profileId,
    AiConfiguration configuration,
    String key,
  ) async {
    if (key.trim().isEmpty || key.length > 4096 || key.contains('\n')) {
      throw const AiFailure('Clé API invalide.');
    }
    await _storage.write(
      key: _id(profileId, configuration.provider),
      value: jsonEncode({
        'endpoint': configuration.canonicalEndpoint,
        'key': key.trim(),
      }),
    );
  }

  @override
  Future<void> deleteProfileKeys(String profileId) async {
    for (final provider in AiProvider.values) {
      await _storage.delete(key: _id(profileId, provider));
    }
  }
}
