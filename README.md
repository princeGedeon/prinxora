# Prinxora

Un espace personnel pour organiser ses projets, ses tâches et ses connaissances.
Les données sont enregistrées sur l’appareil, dans SQLite. Aucun compte Prinxora
n’est nécessaire.

[Télécharger une version](https://github.com/princeGedeon/prinxora/releases)

## Au quotidien

- Objectifs, projets et tâches en liste, Kanban ou chronologie.
- Planning, routines, Pomodoro, sons et notifications système configurables.
- Notes, recherche et liens entre les éléments.
- Plusieurs profils, chacun avec ses données et ses préférences.
- Cinq thèmes : Classique, Afro, Forêt, Océan et Néo, en clair ou en sombre.
- Français, anglais, italien et espagnol. Quelques textes d’aide restent en français.

L’assistant utilise Genkit. Chacun choisit son fournisseur, son modèle et sa
propre clé API. OpenAI, Gemini, Anthropic, Ollama et les API compatibles OpenAI
sont proposés. En mode Travail guidé, les tâches et créneaux sont présentés pour
relecture avant d’être enregistrés. Sans IA, les fonctions locales restent disponibles.

## Installation

Dans les assets de la release, choisir le fichier de son système : setup Windows,
APK Android de test, DMG/ZIP macOS ou paquet Debian/archive Linux. Seuls les builds
réussis sont joints. Les paquets Windows et macOS ne sont pas signés pour une
distribution publique ; l’APK de test n’est pas destiné à Google Play.

[Instructions par système](docs/installation.md)

## Sauvegarde et transfert

Dans le profil source, ouvrir **Paramètres → Sauvegarder**. Transférer le fichier
JSON puis le charger avec **Paramètres → Restaurer** dans le profil de destination.
La restauration remplace les données de ce profil. Il n’y a pas de synchronisation
automatique. Les clés API restent dans le coffre de l’appareil et ne sont pas exportées.

[Guide de transfert](docs/manual-transfer.md) · [Configurer l’assistant](docs/assistant-ai.md)

Le projet est en développement. Les connexions Notion/Google Calendar, les
rappels application fermée et les modules de recherche avancés restent à venir.

Développement : [architecture](docs/architecture.md) · [compilation et releases](docs/releasing.md).

Créé par [Prince Gedeon GUEDJE](https://princegedeon.github.io/).
