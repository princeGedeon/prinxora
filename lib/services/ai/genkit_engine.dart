import 'dart:async';

import 'package:genkit/genkit.dart' as g;
import 'package:genkit_openai/genkit_openai.dart' as o;
import 'package:genkit_anthropic/genkit_anthropic.dart' as a;
import 'package:genkit_google_genai/genkit_google_genai.dart' as google;
import 'package:http/http.dart' as http;
import 'package:schemantic/schemantic.dart';

import '../../features/assistant/models/assistant_models.dart';

abstract interface class AssistantEngine {
  Future<AiReply> complete({
    required AiConfiguration configuration,
    required String? key,
    required List<ChatMessage> messages,
    required String system,
    required List<Map<String, dynamic>> tools,
  });
  void cancel();
  Future<void> dispose();
}

/// Stable Genkit generation/tools only: no experimental agent API or backend.
class GenkitAssistantEngine implements AssistantEngine {
  GenkitAssistantEngine({http.Client? client})
    : _client = client ?? http.Client();
  final http.Client _client;
  final _cancellation = g.CancellationController();
  g.Genkit? _ai;
  bool _disposed = false;
  @override
  Future<AiReply> complete({
    required AiConfiguration configuration,
    required String? key,
    required List<ChatMessage> messages,
    required String system,
    required List<Map<String, dynamic>> tools,
  }) async {
    configuration.validate();
    if (_disposed) {
      throw const AiFailure('Demande annulée.');
    }
    final g.Genkit ai;
    final g.ModelRef model;
    switch (configuration.provider) {
      case AiProvider.openai || AiProvider.ollama || AiProvider.compatible:
        ai = g.Genkit(
          isDevEnv: false,
          promptDir: null,
          plugins: [
            o.openAI(
              apiKey: key ?? 'ollama-local',
              baseUrl: configuration.canonicalEndpoint,
              httpClient: _client,
              models: [
                o.CustomModelDefinition(
                  name: configuration.model,
                  kind: o.OpenAIModelKind.chat,
                ),
              ],
            ),
          ],
        );
        model = o.openAI.model(configuration.model);
      case AiProvider.anthropic:
        ai = g.Genkit(
          isDevEnv: false,
          promptDir: null,
          plugins: [a.anthropic(apiKey: key ?? '', httpClient: _client)],
        );
        model = a.anthropic.model(configuration.model);
      case AiProvider.gemini:
        ai = g.Genkit(
          isDevEnv: false,
          promptDir: null,
          plugins: [google.googleAI(apiKey: key ?? '', store: false)],
        );
        model = google.googleAI.gemini(
          configuration.model.replaceFirst(RegExp(r'^models/'), ''),
        );
    }
    _ai = ai;
    final transcript = <ChatMessage>[];
    for (final message in messages) {
      if (transcript.isNotEmpty && transcript.last.role == message.role) {
        final previous = transcript.removeLast();
        transcript.add(
          ChatMessage(message.role, '${previous.text}\n\n${message.text}'),
        );
      } else {
        transcript.add(message);
      }
    }
    for (final definition in tools) {
      ai.defineTool<Map<String, dynamic>, dynamic>(
        name: definition['name'] as String,
        description: definition['description'] as String,
        inputSchema: SchemanticType.from<Map<String, dynamic>>(
          jsonSchema: Map<String, Object?>.from(
            definition['parameters'] as Map,
          ),
          parse: (value) => Map<String, dynamic>.from(value as Map),
        ),
        // The framework pauses here. Tools never mutate repositories themselves.
        fn: (input, context) async {
          context.cancel?.throwIfCancelled();
          return g.ToolResult.interrupt({'approvalRequired': true});
        },
      );
    }
    try {
      final response = await ai
          .generate(
            model: model,
            config: switch (configuration.provider) {
              AiProvider.openai ||
              AiProvider.ollama ||
              AiProvider.compatible => o.OpenAIChatOptions(maxTokens: 4096),
              AiProvider.anthropic => a.AnthropicOptions(maxTokens: 4096),
              AiProvider.gemini => google.GeminiOptions(maxOutputTokens: 4096),
            },
            system: system,
            messages: transcript
                .map(
                  (m) => g.Message(
                    role: m.role == 'user' ? g.Role.user : g.Role.model,
                    content: [g.TextPart(text: m.text)],
                  ),
                )
                .toList(),
            toolNames: tools.isEmpty
                ? null
                : tools.map((t) => t['name'] as String).toList(),
            maxTurns: 2,
            cancel: _cancellation.token,
          )
          .timeout(const Duration(seconds: 75));
      if (_disposed ||
          _cancellation.token.isCancelled ||
          response.finishReason == g.FinishReason.aborted) {
        throw const AiFailure('Demande annulée.');
      }
      if (response.finishReason == g.FinishReason.failed) {
        throw const AiFailure(
          'Le service a refusé la génération. Vérifiez la clé, le modèle et le quota.',
        );
      }
      if (response.toolRequests.length > 1) {
        throw const AiFailure('Demandez une seule proposition à la fois.');
      }
      return AiReply(
        response.text,
        response.toolRequests
            .map(
              (call) => AiToolCall(
                call.name,
                Map<String, dynamic>.from(call.input as Map? ?? {}),
              ),
            )
            .toList(),
      );
    } on AiFailure {
      rethrow;
    } on TimeoutException {
      cancel();
      throw const AiFailure(
        'Le modèle ne répond pas. Réessayez ou choisissez un autre modèle.',
      );
    } catch (_) {
      // SDK exceptions may carry a raw provider payload. Never persist/display it.
      throw const AiFailure(
        'Génération impossible. Vérifiez le modèle, la clé, le quota ou le service Ollama.',
      );
    }
  }

  @override
  void cancel() {
    _cancellation.cancel('profile changed or user cancelled');
    _client.close();
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    cancel();
    await _ai?.shutdown();
  }
}
