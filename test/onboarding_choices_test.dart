import 'package:flutter_test/flutter_test.dart';
import 'package:prinxora/features/onboarding/controllers/onboarding_choices.dart';
import 'package:prinxora/features/onboarding/controllers/proposal_builder.dart';
import 'package:prinxora/features/workspace/models/workspace_item.dart';

void main() {
  test('context changes suggested goals and keeps free text available', () {
    expect(suggestedGoals({'Recherche'}), contains('Préparer une publication'));
    expect(
      suggestedGoals({'Travail'}),
      isNot(contains('Préparer une publication')),
    );
    expect(
      mergeChoices(['Un objectif'], 'Un objectif\nUn autre objectif'),
      'Un objectif\nUn autre objectif',
    );
  });
  test('checked routines and typed goals are real draft items, without invented dates', () {
    final proposal = buildProposal(
      goals: mergeChoices(['Finir mon article'], 'Autre objectif'),
      projects: 'Publication',
      tasks: 'Relire',
      context: '',
      routines: ['Lire chaque jour'],
    );
    expect(
      proposal.where((i) => i.kind == ItemKind.routine).single.title,
      'Lire chaque jour',
    );
    expect(proposal.where((i) => i.kind == ItemKind.goal).length, 2);
    expect(proposal.every((i) => i.due == null), isTrue);
  });
}
