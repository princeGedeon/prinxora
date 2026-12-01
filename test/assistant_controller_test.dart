import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prinxora/core/database/local_database.dart';
import 'package:prinxora/core/providers.dart';
import 'package:prinxora/features/assistant/controllers/assistant_controller.dart';
import 'package:prinxora/features/assistant/controllers/assistant_tools.dart';
import 'package:prinxora/features/assistant/models/assistant_models.dart';
import 'package:prinxora/features/workspace/controllers/workspace_controller.dart';
import 'package:prinxora/features/workspace/models/workspace_item.dart';

import 'support/fake_assistant.dart';

void main() {
  late LocalDatabase db;
  late ProviderContainer container;
  late MemoryAiSecrets secrets;
  late FakeAssistantEngine engine;
  late AssistantController controller;
  setUp(() {
    db = LocalDatabase(':memory:');
    secrets = MemoryAiSecrets();
    engine = FakeAssistantEngine();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        aiSecretStoreProvider.overrideWithValue(secrets),
        aiEngineFactoryProvider.overrideWithValue(() => engine),
      ],
    );
    controller = container.read(assistantControllerProvider.notifier);
  });
  tearDown(() {
    container.dispose();
    db.close();
  });
  Future<void> configure() => controller.saveConfiguration(
    const AiConfiguration(model: 'unit-model'),
    'unit-credential-private',
  );

  test(
    'keys never enter SQLite or its backup and model can be changed',
    () async {
      await configure();
      controller.selectModel('another-model');
      expect(
        container.read(assistantControllerProvider).configuration.model,
        'another-model',
      );
      expect(db.encodeSnapshot(), isNot(contains('unit-credential-private')));
      expect(secrets.values.values.single, 'unit-credential-private');
    },
  );
  test(
    'core stays usable with no provider key and no network request',
    () async {
      refWorkspace() => container.read(workspaceControllerProvider.notifier);
      refWorkspace().save(WorkspaceItem(kind: ItemKind.task, title: 'Sans IA'));
      await controller.saveConfiguration(
        const AiConfiguration(model: 'unit-model'),
        '',
      );
      await controller.send('Bonjour');
      expect(engine.calls, 0);
      expect(refWorkspace().items.single.title, 'Sans IA');
      expect(
        container.read(assistantControllerProvider).error,
        contains('clé'),
      );
    },
  );
  test(
    'discussion sends no tools and does not send unselected private notes',
    () async {
      await configure();
      container
          .read(workspaceControllerProvider.notifier)
          .save(
            WorkspaceItem(
              kind: ItemKind.note,
              title: 'Secret local',
              body: 'PRIVATE_NOT_SELECTED',
            ),
          );
      await controller.send('Bonjour');
      expect(engine.tools, isEmpty);
      expect(engine.system, isNot(contains('PRIVATE_NOT_SELECTED')));
      expect(container.read(workspaceControllerProvider).items.length, 1);
    },
  );
  test(
    'guided drafts write only after approval and cannot be applied twice',
    () async {
      await configure();
      controller.setMode(AssistantMode.guided);
      engine.answer = () async => const AiReply('', [
        AiToolCall('propose_items', {
          'items': [
            {'kind': 'task', 'title': 'Action proposée'},
          ],
        }),
      ]);
      await controller.send('Propose une tâche');
      expect(container.read(workspaceControllerProvider).items, isEmpty);
      final proposal = container.read(assistantControllerProvider).proposal!;
      controller.applyProposal(proposal.items);
      expect(
        container.read(workspaceControllerProvider).items.single.title,
        'Action proposée',
      );
      expect(
        () => controller.applyProposal(proposal.items),
        throwsA(isA<AiFailure>()),
      );
      expect(container.read(workspaceControllerProvider).items.length, 1);
    },
  );
  test(
    'provider echoed credential is masked in reply draft and stored history',
    () async {
      await configure();
      controller.setMode(AssistantMode.guided);
      engine.answer = () async =>
          const AiReply('echo unit-credential-private', [
            AiToolCall('propose_items', {
              'items': [
                {
                  'kind': 'note',
                  'title': 'Résultat',
                  'body': 'echo unit-credential-private',
                },
              ],
            }),
          ]);
      await controller.send('Bonjour');
      final state = container.read(assistantControllerProvider);
      expect(
        state.messages.last.text,
        isNot(contains('unit-credential-private')),
      );
      expect(
        state.proposal!.items.single.body,
        isNot(contains('unit-credential-private')),
      );
      expect(db.encodeSnapshot(), isNot(contains('unit-credential-private')));
    },
  );
  test(
    'cancellation discards a late tool response without creating items',
    () async {
      await configure();
      controller.setMode(AssistantMode.guided);
      final response = Completer<AiReply>();
      engine.answer = () => response.future;
      final pending = controller.send('Prépare une tâche');
      await Future<void>.delayed(Duration.zero);
      controller.cancel();
      response.complete(
        const AiReply('', [
          AiToolCall('propose_items', {
            'items': [
              {'kind': 'task', 'title': 'Tardive'},
            ],
          }),
        ]),
      );
      await pending;
      expect(engine.cancelled, isTrue);
      expect(container.read(assistantControllerProvider).proposal, isNull);
      expect(container.read(workspaceControllerProvider).items, isEmpty);
    },
  );
  test('secure vault failure has no plaintext fallback', () async {
    secrets.fail = true;
    await expectLater(configure(), throwsA(isA<AiFailure>()));
    expect(db.encodeSnapshot(), isNot(contains('unit-credential-private')));
    expect(engine.calls, 0);
  });
  test('local Ollama works without a key', () async {
    await controller.saveConfiguration(
      const AiConfiguration(
        provider: AiProvider.ollama,
        endpoint: 'http://localhost:11434/v1',
        model: 'local-model',
      ),
      '',
    );
    await controller.send('Bonjour');
    expect(engine.calls, 1);
  });
  test('plain HTTP LAN needs consent and public plain HTTP is refused', () {
    // Transport consent is separate from authentication and model selection.
    expect(
      () => const AiConfiguration(
        provider: AiProvider.ollama,
        endpoint: 'http://192.168.1.20:11434/v1',
        model: 'a',
      ).validate(),
      throwsA(isA<AiFailure>()),
    );
    const AiConfiguration(
      provider: AiProvider.ollama,
      endpoint: 'http://192.168.1.20:11434/v1',
      model: 'a',
      allowInsecureLan: true,
    ).validate();
    expect(
      () => const AiConfiguration(
        provider: AiProvider.ollama,
        endpoint: 'http://example.com/v1',
        model: 'a',
        allowInsecureLan: true,
      ).validate(),
      throwsA(isA<AiFailure>()),
    );
  });
  test(
    'Ollama can run without a key even if the system vault is unavailable',
    () async {
      secrets.fail = true;
      await controller.saveConfiguration(
        const AiConfiguration(
          provider: AiProvider.ollama,
          endpoint: 'http://localhost:11434/v1',
          model: 'local-model',
        ),
        '',
      );
      await controller.send('Bonjour');
      expect(engine.calls, 1);
    },
  );
  test('tools cannot link a draft to an unshared existing project', () {
    final hidden = WorkspaceItem(kind: ItemKind.project, title: 'Private');
    final tools = AssistantTools(
      items: [hidden],
      allowedIds: {},
      preferences: {},
    );
    expect(
      () => tools.prepare(
        AiToolCall('propose_items', {
          'items': [
            {'kind': 'task', 'title': 'T', 'project_ref': hidden.id},
          ],
        }),
      ),
      throwsA(isA<AiFailure>()),
    );
  });
  test('tools validate kinds and reject unsupported actions', () {
    final tools = AssistantTools(items: [], allowedIds: {}, preferences: {});
    expect(
      () => tools.prepare(const AiToolCall('delete_everything', {})),
      throwsA(isA<AiFailure>()),
    );
    expect(
      () => tools.prepare(
        const AiToolCall('propose_items', {
          'items': [
            {'kind': 'task', 'title': ''},
          ],
        }),
      ),
      throwsA(isA<AiFailure>()),
    );
  });
}
