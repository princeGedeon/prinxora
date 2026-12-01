# Historique

## 0.2.1

Compilation Android avec le SDK 37 requis par le plugin de notifications.
La version minimale d’Android et le format des données restent inchangés.

## 0.2.0

Notifications système facultatives par profil : fin de phase Pomodoro,
échéances proches, test, catégories et masquage des titres. Déduplication
persistante et absence de rappels anciens en rafale. Fonctionne application ouverte.

Assistant Genkit avec clés personnelles dans le coffre système, OpenAI, Ollama,
Gemini, Anthropic et endpoints compatibles. Choix et changement de modèle,
contexte sélectionné, conversation locale, brouillons modifiables et validation
avant écriture. Ollama accepte une adresse IP privée avec confirmation HTTP.

Cinq thèmes nommés Classique, Afro, Forêt, Océan et Néo, formes et titres distincts.
Questionnaire avec choix multiples, suggestions contextuelles, routines et champs
libres. Disponibilités indicatives enregistrées. README raccourci.

## 0.1.0

Choix de langue par profil : français, anglais, italien et espagnol. Traduction
des contrôles et parcours principaux, dialogues système et dates localisés ;
documentation des textes d’aide encore en français. Workflow de release étendu
aux APK de test Android, archives natives Linux/macOS, paquet Debian et DMG.

Cinq palettes complètes, mode clair/sombre indépendant, accent personnalisable,
préférences par profil et contrôles de contraste. Sons Pomodoro originaux pour les
trois fins de phase, choix de sonnerie, volume, mode silencieux et bouton de test.

Ajout de profils locaux indépendants : registre SQLite, reprise sans déplacement
de la base existante, création, sélection, nom/avatar/couleur, archivage réversible,
questionnaire par profil, pause du Pomodoro au changement et sauvegardes identifiées.

Identité visuelle Prinxora et icônes de plateformes, auteur Prince Gedeon GUEDJE
et site dans l’installateur. Runner macOS ajouté, droits d’accès aux fichiers
configurés. Export mobile via partage natif et filtre JSON iOS ; documentation
d’installation et de transfert manuel interplateforme. Validation Mac/Linux/mobile
sur appareil encore à effectuer. L’assistant IA reste à développer.

Premier socle Windows : questionnaire, SQLite, Riverpod, routes, tâches,
objectifs/projets, Kanban, chronologie datée, planning avec propositions,
routines quotidiennes, Pomodoro, notes, graphe, bilan cumulatif, thèmes,
sauvegarde/restauration et exports. Architecture par fonctionnalités avec
séparation vues/contrôleurs/repositories/services. Tests et packaging Windows.

Cette version ne comprend pas encore toutes les fonctions des cahiers des charges.
