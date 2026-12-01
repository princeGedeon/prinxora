import 'package:prinxora/features/assistant/models/assistant_models.dart';
import 'package:prinxora/services/ai/genkit_engine.dart';
import 'package:prinxora/services/ai/secret_store.dart';

class MemoryAiSecrets implements AiSecretStore {
  final Map<String, String> values = {};
  bool fail = false;
  String id(String profile, AiConfiguration config) =>
      '$profile/${config.provider.name}/${config.canonicalEndpoint}';
  @override
  Future<String?> read(String profileId, AiConfiguration configuration) async {
    if (fail) {
      throw StateError('Vault unavailable');
    }
    return values[id(profileId, configuration)];
  }

  @override
  Future<void> write(
    String profileId,
    AiConfiguration configuration,
    String key,
  ) async {
    if (fail) {
      throw StateError('Vault unavailable');
    }
    values[id(profileId, configuration)] = key;
  }

  @override
  Future<void> deleteProfileKeys(String profileId) async =>
      values.removeWhere((key, _) => key.startsWith('$profileId/'));
}

class FakeAssistantEngine implements AssistantEngine {
  Future<AiReply> Function()? answer;
  AiConfiguration? config;
  String? system;
  List<Map<String, dynamic>> tools = [];
  int calls = 0;
  bool cancelled = false;
  @override
  Future<AiReply> complete({
    required AiConfiguration configuration,
    required String? key,
    required List<ChatMessage> messages,
    required String system,
    required List<Map<String, dynamic>> tools,
  }) async {
    calls++;
    config = configuration;
    this.system = system;
    this.tools = tools;
    return answer == null ? const AiReply('Une réponse de test.') : answer!();
  }

  @override
  void cancel() => cancelled = true;
  @override
  Future<void> dispose() async {}
}
