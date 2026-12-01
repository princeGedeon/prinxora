import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../features/assistant/models/assistant_models.dart';

/// Discovery only. All chat generation and tool execution are handled by Genkit.
class ModelCatalog {
  ModelCatalog(this.client);
  final http.Client client;
  Future<List<String>> models(AiConfiguration config, String? key) async {
    config.validate(requireModel: false);
    final headers = <String, String>{};
    if (key != null && key.isNotEmpty) {
      switch (config.provider) {
        case AiProvider.anthropic:
          headers['x-api-key'] = key;
        case AiProvider.gemini:
          headers['x-goog-api-key'] = key;
        default:
          headers['Authorization'] = 'Bearer $key';
      }
    }
    if (config.provider == AiProvider.anthropic) {
      headers['anthropic-version'] = '2023-06-01';
    }
    try {
      final response = await client
          .get(
            Uri.parse('${config.canonicalEndpoint}/models'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 30));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AiFailure(switch (response.statusCode) {
          401 || 403 => 'Accès refusé : vérifiez la clé et les permissions.',
          404 =>
            'Liste des modèles indisponible. Saisissez un modèle manuellement.',
          429 => 'Quota ou limite de débit atteint chez le fournisseur.',
          _ => 'Le fournisseur a refusé la connexion (${response.statusCode}).',
        });
      }
      if (response.bodyBytes.length > 2 * 1024 * 1024) {
        throw const AiFailure('Liste de modèles trop volumineuse.');
      }
      final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map;
      final raw = data['data'] ?? data['models'];
      if (raw is! List) {
        throw const AiFailure(
          'Format de liste inconnu. Saisissez un modèle manuellement.',
        );
      }
      return raw
          .whereType<Map>()
          .where(
            (m) =>
                config.provider != AiProvider.gemini ||
                m['supportedGenerationMethods'] == null ||
                (m['supportedGenerationMethods'] as List).contains(
                  'generateContent',
                ),
          )
          .take(200)
          .map(
            (m) => (m['id'] ?? m['name'] ?? '').toString().replaceFirst(
              RegExp(r'^models/'),
              '',
            ),
          )
          .where((m) => m.isNotEmpty && m.length <= 160)
          .toSet()
          .toList()
        ..sort();
    } on AiFailure {
      rethrow;
    } on TimeoutException {
      throw const AiFailure(
        'Le service ne répond pas. Vérifiez son adresse et le réseau.',
      );
    } catch (_) {
      throw const AiFailure(
        'Connexion impossible ou réponse invalide. Vérifiez la configuration.',
      );
    }
  }
}
