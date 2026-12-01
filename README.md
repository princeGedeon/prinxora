# Prinxora

Créé par **Prince Gedeon GUEDJE** · [Site de l’auteur](https://princegedeon.github.io/).

Application personnelle **Flutter / Dart**, locale et utilisable hors connexion.
**Windows en priorité**, puis Android, iOS et Linux. Données dans SQLite,
sans serveur, sans compte et sans IA obligatoire.

> Version **0.1.0**, premier socle utilisable. Ce n’est pas encore la réalisation
> intégrale des cahiers des charges. Les PDF de cadrage restent locaux et ne
> font pas partie du dépôt public.

## Installer et transférer ses données

Téléchargements : **[GitHub Releases](https://github.com/princeGedeon/prinxora/releases)**.
Les assets n’apparaissent qu’après réussite des jobs de construction. Les noms
indiquent le système et l’architecture ; ne pas installer un binaire d’un autre OS.

**Windows** : lancer `dist/Prinxora-0.1.0-windows-x64-setup.exe` lorsqu’il a été
généré, puis suivre l’assistant. Pour la version portable, extraire tout le ZIP
et ouvrir `prinxora.exe` en conservant les dossiers qui l’accompagnent.

**macOS / Linux / Android** : voir le [guide d’installation par système](docs/installation.md).
Le workflow de release construit un ZIP/DMG Mac, un tar.gz/deb Linux et un APK
Android de test. Seuls les résultats réussis sont joints. Aucun build Mac/Linux
n’est validé manuellement depuis cette machine Windows. Un EXE Windows n’est pas
installable sur Mac. Les signatures/notarisation et tests sur appareil restent
distincts d’une compilation CI réussie.

**Exporter puis charger sur un autre appareil** :

1. Dans le profil source : **Paramètres → Sauvegarder** pour créer un JSON.
2. Sur ordinateur, choisir l’emplacement. Sur Android/iOS, utiliser le menu natif
   de partage et vérifier la destination ; par exemple « Enregistrer dans Fichiers ».
3. Transférer manuellement le JSON (USB, AirDrop ou autre moyen choisi).
4. Sur l’appareil cible : ouvrir/créer le profil voulu puis **Paramètres → Restaurer**.
5. Choisir le JSON, vérifier source/destination et confirmer le remplacement.

Le même format **JSON Prinxora v1** est conçu pour Windows, macOS, Linux,
Android et iOS. Le code de partage mobile est ajouté mais reste à tester sur
appareil réel. Pas de synchronisation cloud, pas de fusion automatique et pas
d’IA nécessaire. Sauvegarder les deux côtés avant de remplacer des données.
Les exports CSV/Markdown/`.ics` sont destinés aux autres outils, pas à une
restauration complète de Prinxora.

Guide complet : [transfert manuel, formats et limites](docs/manual-transfer.md).

## Fonctionnel dans cette version

- Langues par profil : français, anglais, italien et espagnol pour la navigation,
  les actions et les principaux formulaires. Certains textes d’aide et messages
  techniques restent en français ; voir [les limites de traduction](docs/languages.md).
- Cinq palettes complètes : **Prinxora**, **Terre & Indigo**, **Forêt & Cuivre**,
  **Soleil & Océan**, **Néo**. Chacune existe en clair/sombre et suit éventuellement
  le système. Accent personnalisable, contrastes vérifiés et choix propre au profil.
- Sons Pomodoro à chaque fin de travail, pause courte et pause longue : sonneries
  Carillon/Boisé/Cristal, volume, mode silencieux et test dans Paramètres. Fonctionne
  tant que l’application est ouverte sous Windows ; pas d’alerte système application
  fermée. Sur mobile, l’exécution en arrière-plan dépend des restrictions de l’OS.
- Plusieurs profils locaux, nom/avatar/couleur, sélection depuis l’avatar ou les
  paramètres, et archivage réversible. Une base SQLite par profil. Le premier
  profil conserve la base existante sans déplacer ni écraser son contenu.
- Questionnaire, préférences et Pomodoro propres à chaque profil. Le changement
  de profil demande la mise en pause d’un minuteur actif et ferme les formulaires
  non enregistrés. La dernière sélection est retrouvée au prochain lancement.
- Questionnaire initial facultatif, récit libre conservé en note, aperçu avant
  création. Un objectif/projet/tâche par ligne ; pas de fausse extraction IA.
- Objectifs, projets, tâches, notes, relations, progression calculée et archivage
  réversible. Les modifications sont enregistrées dans SQLite.
- Tableau de bord responsive basé sur les données réelles, recherche locale,
  navigation clavier (`Ctrl+K`, `Ctrl+N`), thèmes clair/sombre/système.
- Tâches en liste et Kanban (appui long pour déplacer, menu pour le clavier).
- Chronologie datée de type Gantt **sans dépendances ni déplacement des barres**.
- Planning jour/semaine/mois, créneaux manuels et propositions déterministes
  validées avant création. Disponibilités lundi–vendredi configurables, échéances
  respectées, pauses de 15 minutes et contrôle des chevauchements.
- Routines **quotidiennes** avec historique des jours cochés.
- Pomodoro : travail, pauses courtes/longues, cycles, tâche facultative,
  pause/reprise et heure de fin persistée. Pas de démarrage automatique de la pause.
- Graphe des relations explicites, navigation entre éléments.
- Bilan **cumulatif**, note de bilan manuelle.
- Sauvegarde/restauration JSON versionnée et transactionnelle, sauvegarde de
  sécurité avant remplacement, exports CSV, `.ics` et notes Markdown. Sélecteur
  d’enregistrement desktop et menu natif de partage mobile (à valider sur appareil).

## Non encore disponible

Notifications système, routines avancées, sous-tâches et dépendances, vrai Gantt
éditable, historique de bilans hebdomadaires, pièces jointes, import `.ics`,
Google Calendar, Notion, champs personnalisés, modules scientifiques détaillés,
apprentissage, carrière, financements, veille et IA. Le périmètre cible reste
celui des PDF et des décisions du projet ; ces fonctions ne sont pas simulées.

L’interface est adaptative et les runners mobiles/Linux sont présents, mais cela
**ne signifie pas que ces plateformes ont été validées sur appareil réel**.
Le partage mobile doit encore être validé sur Android, iPhone et iPad réels.

## Développer et lancer sous Windows

Environnement initial : Flutter **3.50.1 stable**, Dart **3.14.0**, Visual Studio
avec outils C++ pour desktop, SDK Windows et mode développeur Windows activé.
Le package `material_ui` est celui utilisé par le modèle de cette version de
Flutter ; ne pas le mélanger avec les anciennes classes Material d’un autre SDK.

```powershell
flutter doctor -v
flutter pub get --enforce-lockfile
flutter analyze
flutter test
flutter run -d windows
```

`pubspec.lock` doit être versionné. Riverpod gère l’état et l’injection,
`go_router` les routes. SQLite utilise directement `sqlite3` avec native assets :
pas de second moteur de stockage ni d’ORM ajouté sans besoin.

## Compiler et distribuer

```powershell
flutter build windows --release
powershell -ExecutionPolicy Bypass -File tool/package_windows.ps1 -Version 0.1.0
```

Le programme se trouve dans `build/windows/x64/runner/Release/prinxora.exe`.
**Ne distribuez jamais cet EXE seul** : conservez tout le dossier Release.
L’archive portable est créée dans `dist/`. Avec Inno Setup 6 installé, le même
script produit un installateur utilisateur sans droits administrateur.
Les binaires ne sont pas signés Authenticode : Windows peut afficher un avertissement.
Une validation sur machine propre reste nécessaire avant diffusion publique.

## Données et confidentialité

Le chemin de SQLite est visible dans Paramètres. Aucun appel réseau métier,
aucune télémétrie et aucun compte requis. La base et les exports ne sont pas
chiffrés. Protégez votre session et vos sauvegardes. N’ajoutez pas de clés API
aux notes. Les données de chaque appareil sont indépendantes : **pas de sync
automatique**. Une restauration remplace les données, elle ne les fusionne pas.

L’export `.ics` distingue les créneaux (`VEVENT`) des échéances (`VTODO`).
Certains calendriers, notamment Google Calendar, n’affichent pas les VTODO
importés. Un export n’est pas une connexion ni une synchronisation.

## Architecture et livraison GitHub

- [Architecture](docs/architecture.md)
- [Sauvegardes](docs/data-and-backups.md)
- [Livraisons et signatures](docs/releasing.md)
- [Installation Windows/macOS/Linux/Android/iOS](docs/installation.md)
- [Export et chargement manuel entre appareils](docs/manual-transfer.md)
- [Assistant IA : état et architecture envisagée](docs/assistant-ai.md)
- [Langues de l’interface](docs/languages.md)

**L’assistant IA n’est pas encore implémenté.** La recommandation est un assistant
Dart avec outils métier typés et validation des changements, sans backend
LangChain/Python obligatoire. Ne pas fournir de clé API tant que la configuration
sécurisée dans l’application n’existe pas.

Le dépôt Prinxora est indépendant. Les workflows se trouvent dans
`.github/workflows/` : construction/release Windows sur tag et validation manuelle
macOS/Linux. Le workflow détecte aussi un projet dans `pilotresearch/` si le code
est réutilisé dans un dépôt parent. Les PDF de cadrage, bases, sauvegardes et secrets
ne doivent pas être commités.

L’application elle-même ne pousse jamais de code ou de données vers GitHub.
Le dépôt et les releases relèvent uniquement des commandes de développement.
