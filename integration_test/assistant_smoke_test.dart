import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:prinxora/features/assistant/models/assistant_models.dart';
import 'package:prinxora/services/ai/secret_store.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'native vault writes reads and deletes an isolated test credential',
    (tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      const vault = SecureAiSecretStore();
      final profile =
          'integration-test-${DateTime.now().microsecondsSinceEpoch}';
      const config = AiConfiguration(model: 'unit-model');
      try {
        await tester.runAsync(() async {
          await vault.write(profile, config, 'not-a-real-api-key');
          expect(await vault.read(profile, config), 'not-a-real-api-key');
          expect(
            await vault.read(
              profile,
              const AiConfiguration(
                provider: AiProvider.compatible,
                endpoint: 'https://example.com/v1',
                model: 'unit-model',
              ),
            ),
            isNull,
          );
          await vault.deleteProfileKeys(profile);
          expect(await vault.read(profile, config), isNull);
        });
      } finally {
        await tester.runAsync(() => vault.deleteProfileKeys(profile));
      }
    },
  );
}
