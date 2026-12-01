import 'dart:convert';

import '../../workspace/repositories/workspace_repository.dart';
import '../models/assistant_models.dart';

class AssistantRepository {
  AssistantRepository(this.workspace);
  final WorkspaceRepository workspace;
  AiConfiguration loadConfiguration() {
    try {
      return AiConfiguration.fromJson(
        jsonDecode(workspace.preference('assistant.config') ?? '')
            as Map<String, dynamic>,
      );
    } catch (_) {
      return const AiConfiguration();
    }
  }

  List<ChatMessage> loadHistory() {
    try {
      final values =
          jsonDecode(workspace.preference('assistant.history') ?? '[]') as List;
      return values
          .take(60)
          .map((v) => ChatMessage.fromJson(Map<String, dynamic>.from(v as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  void saveConfiguration(AiConfiguration configuration) {
    configuration.validate(requireModel: false);
    workspace.setPreferences({
      'assistant.config': jsonEncode(configuration.toJson()),
    });
  }

  void saveHistory(List<ChatMessage> messages) => workspace.setPreferences({
    'assistant.history': encodeMessages(
      messages.length <= 60 ? messages : messages.sublist(messages.length - 60),
    ),
  });
}
