import 'dart:convert';

import '../../workspace/models/workspace_item.dart';

enum AiProvider { openai, ollama, compatible, anthropic, gemini }

enum AssistantMode { discussion, guided }

extension AiProviderInfo on AiProvider {
  String get label => switch (this) {
    AiProvider.openai => 'OpenAI',
    AiProvider.ollama => 'Ollama',
    AiProvider.compatible => 'API compatible OpenAI',
    AiProvider.anthropic => 'Anthropic',
    AiProvider.gemini => 'Google Gemini',
  };
  String get defaultEndpoint => switch (this) {
    AiProvider.openai => 'https://api.openai.com/v1',
    AiProvider.ollama => 'http://localhost:11434/v1',
    AiProvider.compatible => 'https://api.openai.com/v1',
    AiProvider.anthropic => 'https://api.anthropic.com/v1',
    AiProvider.gemini => 'https://generativelanguage.googleapis.com/v1beta',
  };
}

class AiConfiguration {
  const AiConfiguration({
    this.provider = AiProvider.openai,
    this.endpoint = 'https://api.openai.com/v1',
    this.model = '',
    this.allowInsecureLan = false,
  });
  final AiProvider provider;
  final String endpoint, model;
  final bool allowInsecureLan;
  String get canonicalEndpoint =>
      endpoint.trim().replaceFirst(RegExp(r'/+$'), '');
  bool get local =>
      ['localhost', '127.0.0.1', '::1'].contains(Uri.tryParse(endpoint)?.host);
  bool get privateNetwork {
    if (local) {
      return true;
    }
    final host = Uri.tryParse(endpoint)?.host.toLowerCase() ?? '';
    final parts = host.split('.').map(int.tryParse).toList();
    return (parts.length == 4 &&
            parts.every((n) => n != null && n >= 0 && n <= 255) &&
            (parts[0] == 10 ||
                (parts[0] == 192 && parts[1] == 168) ||
                (parts[0] == 172 && parts[1]! >= 16 && parts[1]! <= 31))) ||
        host.startsWith('fd') && host.contains(':') ||
        host.startsWith('fc') && host.contains(':') ||
        host.endsWith('.local');
  }

  void validate({bool requireModel = true}) {
    final uri = Uri.tryParse(canonicalEndpoint);
    if (uri == null ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        canonicalEndpoint.length > 500 ||
        (uri.scheme != 'https' &&
            !(uri.scheme == 'http' &&
                (local || (privateNetwork && allowInsecureLan)))) ||
        (provider != AiProvider.compatible &&
            provider != AiProvider.ollama &&
            canonicalEndpoint != provider.defaultEndpoint)) {
      throw const AiFailure(
        'Utilisez HTTPS, localhost, ou confirmez explicitement une adresse HTTP de réseau privé. Aucun secret dans l’URL.',
      );
    }
    if ((requireModel && model.trim().isEmpty) ||
        model.length > 160 ||
        (model.isNotEmpty && !RegExp(r'^[A-Za-z0-9._:/-]+$').hasMatch(model))) {
      throw const AiFailure(
        'Indiquez un identifiant de modèle valide fourni par votre service.',
      );
    }
  }

  AiConfiguration withModel(String value) => AiConfiguration(
    provider: provider,
    endpoint: endpoint,
    model: value,
    allowInsecureLan: allowInsecureLan,
  );
  Map<String, dynamic> toJson() => {
    'provider': provider.name,
    'endpoint': canonicalEndpoint,
    'model': model.trim(),
    'allowInsecureLan': allowInsecureLan,
  };
  factory AiConfiguration.fromJson(Map<String, dynamic> data) =>
      AiConfiguration(
        provider: AiProvider.values.byName(data['provider'] as String),
        endpoint: data['endpoint'] as String,
        model: data['model'] as String,
        allowInsecureLan: data['allowInsecureLan'] == true,
      );
}

class ChatMessage {
  const ChatMessage(this.role, this.text);
  final String role, text;
  Map<String, dynamic> toJson() => {'role': role, 'text': text};
  factory ChatMessage.fromJson(Map<String, dynamic> data) {
    final role = data['role'] as String, text = data['text'] as String;
    if (!['user', 'assistant'].contains(role) || text.length > 20000) {
      throw const FormatException('Conversation invalide');
    }
    return ChatMessage(role, text);
  }
}

class AiToolCall {
  const AiToolCall(this.name, this.arguments);
  final String name;
  final Map<String, dynamic> arguments;
}

class AiReply {
  const AiReply(this.text, [this.calls = const []]);
  final String text;
  final List<AiToolCall> calls;
}

class AiFailure implements Exception {
  const AiFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

class AssistantProposal {
  AssistantProposal(this.items, this.summary);
  final List<WorkspaceItem> items;
  final String summary;
}

class AssistantState {
  const AssistantState({
    this.configuration = const AiConfiguration(),
    this.messages = const [],
    this.mode = AssistantMode.discussion,
    this.selectedIds = const {},
    this.busy = false,
    this.hasKey = false,
    this.error,
    this.proposal,
    this.models = const [],
  });
  final AiConfiguration configuration;
  final List<ChatMessage> messages;
  final AssistantMode mode;
  final Set<String> selectedIds;
  final bool busy, hasKey;
  final String? error;
  final AssistantProposal? proposal;
  final List<String> models;
  AssistantState copy({
    AiConfiguration? configuration,
    List<ChatMessage>? messages,
    AssistantMode? mode,
    Set<String>? selectedIds,
    bool? busy,
    bool? hasKey,
    String? error,
    AssistantProposal? proposal,
    bool clearProposal = false,
    List<String>? models,
  }) => AssistantState(
    configuration: configuration ?? this.configuration,
    messages: messages ?? this.messages,
    mode: mode ?? this.mode,
    selectedIds: selectedIds ?? this.selectedIds,
    busy: busy ?? this.busy,
    hasKey: hasKey ?? this.hasKey,
    error: error,
    proposal: clearProposal ? null : proposal ?? this.proposal,
    models: models ?? this.models,
  );
}

String encodeMessages(List<ChatMessage> messages) =>
    jsonEncode(messages.map((m) => m.toJson()).toList());
