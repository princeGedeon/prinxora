const onboardingContexts = [
  'Personnel',
  'Travail',
  'Recherche',
  'Études',
  'Apprentissage',
  'Création',
];
const onboardingRoutines = [
  'Lire un peu chaque jour',
  'Pratiquer une langue',
  'Faire le point sur ma journée',
  'Prendre une pause active',
];
List<String> suggestedGoals(Set<String> contexts) => [
  'Mieux organiser mes journées',
  'Avancer un projet important',
  if (contexts.contains('Recherche')) ...[
    'Préparer une publication',
    'Structurer mes expérimentations',
  ],
  if (contexts.contains('Travail')) 'Suivre mes projets professionnels',
  if (contexts.contains('Études')) 'Préparer mes prochaines échéances',
  if (contexts.contains('Apprentissage')) 'Apprendre régulièrement',
  if (contexts.contains('Création')) 'Publier un contenu personnel',
];

String mergeChoices(Iterable<String> selected, String manual) {
  final seen = <String>{};
  return [...selected, ...manual.split('\n')]
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty && seen.add(s.toLowerCase()))
      .join('\n');
}
