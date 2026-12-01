# Architecture

## Dépendances autorisées

```text
Vue → Contrôleur Riverpod → Repository → Source SQLite
                 ↓
              Service → Adaptateur de plateforme
```

Les vues affichent, recueillent les saisies et confirment les actions. Elles ne
connaissent ni SQL, ni le chemin d’écriture des sauvegardes, ni les fournisseurs
externes. Le code de scheduling est une fonction métier pure, testable sans UI.

- `lib/app/` : bootstrap UI, routeur, shell responsive et thème.
- `lib/core/` : injection, accès SQLite et composants transversaux.
- `lib/features/workspace/models/` : objets communs interconnectés.
- `lib/features/workspace/repositories/` : contrats concrets du stockage local,
  validation complète des relations et opérations transactionnelles.
- `lib/features/workspace/controllers/` : état immuable des données/préférences,
  actions de création, modification et archivage.
- `lib/features/*/views/` : écrans spécialisés ; pas de fichier regroupant tous
  les écrans. Les widgets réellement communs restent mutualisés.
- `lib/features/pomodoro/` : modèle et contrôleur indépendants ; seule la vue
  du Pomodoro et les indicateurs concernés observent son tick.
- `lib/services/` : formats d’export, fichiers et sauvegarde/restauration.

Le modèle commun initial est volontairement limité à six types. Les futurs
essais expérimentaux, références et candidatures devront avoir leurs propres
modèles typés/tables, pas des propriétés JSON arbitraires ajoutées au modèle commun.
Les liens projet/objectif actuels sont facultatifs et utilisent des clés étrangères.
Les relations multiples, sous-tâches et dépendances demanderont des migrations.

## Riverpod

L’assistant facultatif est isolé dans `features/assistant/`. Genkit assure la
génération et les interruptions d’outils ; les règles de création et de planning
restent dans le domaine applicatif. Une proposition n’est persistée qu’après
validation humaine. Le coffre système est séparé du repository SQLite. Les
requêtes et réponses tardives sont invalidées à la fermeture de leur portée.

Le registre des profils est géré par `features/profiles/` (modèle, repository,
contrôleur et dialogues). `app/profile_host.dart` ouvre une portée Riverpod
distincte et une connexion SQLite pour chaque session de profil. Les providers
de la base, des repositories, des contrôleurs et du routeur déclarent explicitement
leurs dépendances de portée. Les services globaux ne contiennent pas de données
métier du profil. La clé de la portée change uniquement avec l’identifiant du
profil, pas lors d’un renommage. Le Pomodoro et les routes de l’ancienne portée
sont détruits au changement de profil.

Le bootstrap injecte une base unique dans `ProviderScope`. Les providers
construisent repositories, services et contrôleurs. Les tests remplacent la base
par SQLite mémoire. Aucun singleton global, aucun mélange de systèmes d’état.
`NotifierProvider` publie des snapshots immuables. Les états de vue éphémères
(filtre, date affichée, champ saisi) restent locaux aux widgets.

## Navigation et responsive

`go_router` organise les routes et protège le premier lancement par le
questionnaire facultatif. Le shell héberge un Navigator **contraint en hauteur** ;
le défilement appartient aux routes feuilles, pas au Navigator. Barre latérale
à partir de 1 050 px, tiroir en dessous. Les listes, tableaux et graphes gardent
des stratégies de défilement explicites. Le graphe ne déduit aucune relation.

## Stockage

Schéma versionné par `PRAGMA user_version`, transactions, clés étrangères et
index. Les dates de début/fin sont exportées en UTC et affichées dans le fuseau
local. Les coches de routine sont associées à une date civile locale.
La version initiale est synchrone et adaptée aux volumes personnels modestes ;
des requêtes paginées/index plein texte et un isolate seront à envisager avant
l’indexation de bibliothèques documentaires volumineuses.

## Limites assumées

Pas de backend obligatoire, synchronisation, chiffrement de base ou
service permanent. Le scheduler ne modifie pas les échéances et ne prend pas
encore en compte de dépendances. Les liaisons séance–tâche utilisent un marqueur
interne provisoire dans le texte ; les remplacer par une relation structurée
avant de développer la synchronisation calendrier.
