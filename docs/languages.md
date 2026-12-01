# Langues de l’interface

Sélection dans **Paramètres → Langue de l’application** ou dans le questionnaire
initial : **Français, English, Italiano, Español**. Le changement est immédiat,
conservé dans SQLite pour le profil courant et inclus dans sa sauvegarde JSON.
Le profil historique conserve le français par défaut.

La navigation, les principaux boutons, formulaires, statuts, titres de pages et
contrôles sont traduits. Les dialogues Material et les dates suivent également
la langue choisie. Les noms et les textes écrits par l’utilisateur ne sont jamais
traduits automatiquement.

Cette première passe est progressive : certains textes d’aide détaillés,
messages techniques, synthèses et exports textuels restent en français. La
documentation est encore rédigée en français. Ne pas annoncer une traduction
exhaustive avant d’avoir terminé la revue de chaque parcours.

`core/l10n/app_strings.dart` contient le délégué Flutter et le catalogue hors
ligne. Les appels de traduction sont explicites, sans interception générale des
widgets Text. Les paramètres nommés préservent les noms propres. Les tests
vérifient la présence des trois traductions de chaque entrée, les paramètres,
le basculement des menus et la conservation des titres de tâches.
