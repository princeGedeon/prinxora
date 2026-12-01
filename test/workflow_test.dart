import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

void main() {
  test('all GitHub workflows parse and reference existing jobs', () {
    for (final file in Directory(
      '.github/workflows',
    ).listSync().whereType<File>()) {
      final workflow = loadYaml(file.readAsStringSync()) as YamlMap;
      expect(workflow['on'], isNotNull, reason: file.path);
      final jobs = workflow['jobs'] as YamlMap;
      for (final job in jobs.values.cast<YamlMap>()) {
        final needs = job['needs'];
        for (final name in needs is String ? [needs] : (needs as List? ?? [])) {
          expect(
            jobs.containsKey(name),
            isTrue,
            reason: '$name in ${file.path}',
          );
        }
      }
    }
  });
  test('Windows release is not blocked by optional native jobs', () {
    final workflow = loadYaml(
      File('.github/workflows/prinxora.yml').readAsStringSync(),
    ) as YamlMap;
    final jobs = workflow['jobs'] as YamlMap;
    expect(
      jobs.keys,
      containsAll([
        'windows',
        'android',
        'native',
        'release',
        'publish_extra_assets',
      ]),
    );
    expect(jobs['release']['needs'], 'windows');
    expect(
      jobs['publish_extra_assets']['needs'],
      containsAll(['release', 'android', 'native']),
    );
  });
}
