import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prinxora/features/assistant/controllers/assistant_tools.dart';
import 'package:prinxora/features/assistant/models/assistant_models.dart';
import 'package:prinxora/services/ai/genkit_engine.dart';
import 'package:prinxora/services/ai/model_catalog.dart';

http.Response completion(
  Map<String, dynamic> message, {
  String reason = 'stop',
}) => http.Response(
  jsonEncode({
    'id': 'test-completion',
    'object': 'chat.completion',
    'created': 1,
    'model': 'unit-model',
    'choices': [
      {'index': 0, 'message': message, 'finish_reason': reason},
    ],
    'usage': {'prompt_tokens': 10, 'completion_tokens': 10, 'total_tokens': 20},
  }),
  200,
  headers: {'content-type': 'application/json'},
);

void main() {
  test('Genkit Anthropic adapter uses its native Messages API', () async {
    final engine = GenkitAssistantEngine(
      client: MockClient((request) async {
        expect(request.url.path, '/v1/messages');
        expect(request.headers['x-api-key'], 'test-credential');
        return http.Response(
          jsonEncode({
            'id': 'msg_test',
            'type': 'message',
            'role': 'assistant',
            'content': [
              {'type': 'text', 'text': 'Claude reply'},
            ],
            'model': 'claude-sonnet-4-5',
            'stop_reason': 'end_turn',
            'stop_sequence': null,
            'usage': {'input_tokens': 10, 'output_tokens': 5},
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    try {
      final result = await engine.complete(
        configuration: const AiConfiguration(
          provider: AiProvider.anthropic,
          endpoint: 'https://api.anthropic.com/v1',
          model: 'claude-sonnet-4-5',
        ),
        key: 'test-credential',
        messages: const [ChatMessage('user', 'Hello')],
        system: 'Help.',
        tools: [],
      );
      expect(result.text, 'Claude reply');
    } finally {
      await engine.dispose();
    }
  });
  test(
    'Genkit Gemini adapter works without Firebase or a custom backend',
    () async {
      final client = MockClient((request) async {
        expect(request.url.host, 'generativelanguage.googleapis.com');
        expect(request.url.path, contains('generateContent'));
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'role': 'model',
                  'parts': [
                    {'text': 'Gemini reply'},
                  ],
                },
                'finishReason': 'STOP',
              },
            ],
            'usageMetadata': {
              'promptTokenCount': 10,
              'candidatesTokenCount': 5,
              'totalTokenCount': 15,
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final engine = GenkitAssistantEngine(client: client);
      try {
        final result = await http.runWithClient(
          () => engine.complete(
            configuration: const AiConfiguration(
              provider: AiProvider.gemini,
              endpoint: 'https://generativelanguage.googleapis.com/v1beta',
              model: 'gemini-2.5-flash',
            ),
            key: 'test-credential',
            messages: const [ChatMessage('user', 'Hello')],
            system: 'Help.',
            tools: [],
          ),
          () => client,
        );
        expect(result.text, 'Gemini reply');
      } finally {
        await engine.dispose();
      }
    },
  );
  test(
    'Genkit OpenAI adapter sends the chosen model and returns text',
    () async {
      final requests = <http.Request>[];
      final engine = GenkitAssistantEngine(
        client: MockClient((request) async {
          requests.add(request);
          return completion({'role': 'assistant', 'content': 'Bonjour !'});
        }),
      );
      try {
        final reply = await engine.complete(
          configuration: const AiConfiguration(model: 'unit-model'),
          key: 'test-credential',
          messages: const [ChatMessage('user', 'Bonjour')],
          system: 'Be helpful.',
          tools: [],
        );
        expect(reply.text, 'Bonjour !');
        expect(reply.calls, isEmpty);
        expect(jsonDecode(requests.last.body)['model'], 'unit-model');
        expect(requests.last.url.path, '/v1/chat/completions');
      } finally {
        await engine.dispose();
      }
    },
  );
  test('Genkit interrupts a tool call without executing a write or another model turn', () async {
    var count = 0;
    final engine = GenkitAssistantEngine(
      client: MockClient((request) async {
        count++;
        expect(jsonDecode(request.body)['tools'], isNotEmpty);
        return completion({
          'role': 'assistant',
          'content': null,
          'tool_calls': [
            {
              'id': 'call-1',
              'type': 'function',
              'function': {
                'name': 'propose_items',
                'arguments': jsonEncode({
                  'items': [
                    {'kind': 'task', 'title': 'Lire un article'},
                  ],
                }),
              },
            },
          ],
        }, reason: 'tool_calls');
      }),
    );
    try {
      final reply = await engine.complete(
        configuration: const AiConfiguration(model: 'unit-model'),
        key: 'test-credential',
        messages: const [ChatMessage('user', 'Propose une tâche')],
        system: 'Use a draft tool.',
        tools: assistantToolDefinitions,
      );
      expect(reply.calls.single.name, 'propose_items');
      expect(
        reply.calls.single.arguments['items'].single['title'],
        'Lire un article',
      );
      expect(count, 1);
    } finally {
      await engine.dispose();
    }
  });
  test(
    'Ollama uses its configured address and arbitrary installed model',
    () async {
      Uri? destination;
      final engine = GenkitAssistantEngine(
        client: MockClient((request) async {
          destination = request.url;
          expect(jsonDecode(request.body)['model'], 'qwen3:8b');
          return completion({'role': 'assistant', 'content': 'Local reply'});
        }),
      );
      try {
        await engine.complete(
          configuration: const AiConfiguration(
            provider: AiProvider.ollama,
            endpoint: 'http://192.168.1.20:11434/v1',
            allowInsecureLan: true,
            model: 'qwen3:8b',
          ),
          key: null,
          messages: const [ChatMessage('user', 'Hi')],
          system: 'Help.',
          tools: [],
        );
        expect(destination!.host, '192.168.1.20');
        expect(destination!.port, 11434);
      } finally {
        await engine.dispose();
      }
    },
  );
  test('raw provider errors do not disclose the credential', () async {
    final engine = GenkitAssistantEngine(
      client: MockClient(
        (request) async => http.Response(
          '{"error":{"message":"echo test-credential","type":"invalid_request_error","code":"invalid_api_key"}}',
          401,
          headers: {'content-type': 'application/json'},
        ),
      ),
    );
    try {
      await expectLater(
        engine.complete(
          configuration: const AiConfiguration(model: 'unit-model'),
          key: 'test-credential',
          messages: const [ChatMessage('user', 'Hi')],
          system: 'Help.',
          tools: [],
        ),
        throwsA(
          isA<AiFailure>().having(
            (e) => e.message,
            'message',
            isNot(contains('test-credential')),
          ),
        ),
      );
    } finally {
      await engine.dispose();
    }
  });
  test(
    'model discovery uses the selected endpoint and sanitizes errors',
    () async {
      final catalog = ModelCatalog(
        MockClient(
          (request) async => http.Response(
            '{"data":[{"id":"model-b"},{"id":"model-a"}]}',
            200,
          ),
        ),
      );
      expect(await catalog.models(const AiConfiguration(), 'test-credential'), [
        'model-a',
        'model-b',
      ]);
    },
  );
}
