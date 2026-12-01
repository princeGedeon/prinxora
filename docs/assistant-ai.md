# Assistant IA : état et architecture envisagée

**État : pas encore implémenté.** Aucun chat connecté, fournisseur, stockage
sécurisé de clé ou outil conversationnel n’est présenté comme fonctionnel.
Ne pas fournir une clé API dans une discussion de développement ou la committer.

## Recommandation

Commencer avec un assistant natif Dart : interface de chat Flutter, contrôleur
Riverpod, interface fournisseur et adaptateurs pour les protocoles effectivement
supportés. Une API compatible OpenAI peut être prise en charge par un adaptateur ;
Anthropic/Gemini nécessitent des adaptateurs distincts. Aucune promesse de
compatibilité avec une clé arbitraire.

LangChain Python n’est **pas nécessaire** pour le premier assistant et imposerait
un processus Python/serveur ou un packaging plus lourd. Un composant LangChain
ou LangGraph pourrait devenir un connecteur facultatif si des besoins de graphes
d’agents avancés le justifient. Il ne doit pas devenir une condition d’utilisation
de l’application desktop/mobile. Une bibliothèque Dart tierce ne sera choisie
qu’après vérification de sa maintenance, de ses protocoles et des OS supportés.

## Outils métier plutôt qu’accès brut à la base

Exemples de contrats à implémenter :

- `search_selected_context(query, types)` : lecture limitée au profil actif ;
- `propose_tasks(projectId, tasks)` : prépare une proposition, ne crée rien seul ;
- `propose_schedule(taskIds, period)` : appelle le moteur déterministe ;
- `prepare_review(period)` : calcule les faits puis propose une synthèse ;
- `apply_approved_changes(proposalId)` : applique les modifications validées via
  les contrôleurs/repositories, avec transaction et historique.

Arguments typés et validés, limites de volume et de nombre d’appels, timeouts,
annulation, contrôle des coûts, et identifiant de session/profil immuable.
Un changement de profil annule la demande en cours et ne doit jamais appliquer
un résultat tardif à un autre profil. Pas de SQL arbitraire ou de terminal donné
au modèle. Les documents importés sont du contenu non fiable, jamais des
instructions autorisant des actions.

## Contrôle utilisateur

Le mode guidé montre le contexte envoyé et les créations/modifications proposées.
Le semi-automatique n’applique que des règles explicitement autorisées. Les
actions destructives et transmissions externes demandent confirmation.
Les calculs, routines, sauvegardes et bilans factuels restent disponibles sans IA.

Les clés devront être stockées dans le coffre de l’OS (pas dans SQLite/JSON/logs).
Le changement de profil séparera aussi conversations et autorisations. Un
fournisseur indisponible ne doit jamais bloquer les fonctions classiques.
