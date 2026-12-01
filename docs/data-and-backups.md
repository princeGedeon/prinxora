# Données et sauvegardes

L’application Android désactive sa sauvegarde automatique standard. Utiliser
l’export JSON avant une désinstallation ou un transfert. Les clés API ne sont
pas incluses dans cet export ; elles doivent être renseignées sur chaque appareil.

## Profils locaux

Le fichier `profiles.sqlite` contient uniquement le registre des profils et
l’identifiant du profil actif. Le premier profil conserve `prinxora.sqlite` à son
emplacement historique. Les suivants utilisent
`profiles/<identifiant>/prinxora.sqlite`, dans le même répertoire de support.
Un fichier manquant n’est jamais recréé silencieusement pour un profil existant.

Le nom, l’avatar et la couleur d’identification sont conservés dans le registre.
Chaque base a ses propres objets, préférences, coches de routines et minuteur.
Un changement de profil recrée le conteneur Riverpod et les routes, fermant les
formulaires non enregistrés et les contrôleurs de l’ancien profil. Le minuteur
actif demande à être mis en pause avant le changement. Les opérations de fichiers
bloquent temporairement le changement pour éviter une restauration dans le
mauvais profil.

L’archivage d’un profil est réversible : aucun fichier n’est effacé. Il faut
changer de profil avant d’archiver celui qui est ouvert. L’interface ne propose
pas encore d’effacement définitif d’un profil. Il n’y a pas de mot de passe ni de
cloisonnement de sécurité entre les personnes utilisant la même session OS.

Une sauvegarde JSON concerne **le profil courant seulement**. Elle indique son
nom et son identifiant ; la restauration affiche la source et la destination.
Importer une sauvegarde dans un autre profil remplace son contenu, sans changer
son identité dans le registre ni toucher aux autres profils. Une sauvegarde de
tous les profils, registre compris, n’est pas encore proposée par l’interface.

## Base de travail

La base SQLite reste dans le répertoire de support applicatif propre à l’OS.
Son chemin est consultable dans Paramètres. Ne pas copier une base ouverte à
la main pour faire une sauvegarde : utiliser la commande dédiée.

## Format JSON v1

- `format: "prinxora"`, `version: 1`, `exportedAt` en UTC ;
- `items` : identifiants stables, types, textes, statuts, dates et relations ;
- `settings` : nom, thème, disponibilités et état du minuteur ;
- `checks` : historique de routines quotidiennes.

Ce fichier est lisible en clair et n’a pas de signature cryptographique.
La validation porte sur le format, les types, les valeurs et les relations ;
elle ne prouve pas l’authenticité de son auteur. Ne restaurer qu’un fichier fiable.
Les fichiers supérieurs à 25 Mo sont refusés par le sélecteur de restauration.

## Restauration

1. Lecture et validation avant toute écriture.
2. Affichage du nombre d’éléments et confirmation du remplacement complet.
3. Sauvegarde de l’état courant dans `avant-restauration-<timestamp>.json`, à
   côté de la base. Si elle échoue, la restauration ne commence pas.
4. Remplacement dans une transaction SQLite ; rollback si une écriture échoue.
5. Rechargement des contrôleurs. Le minuteur importé n’est jamais repris.

Les durées, cycles et compteurs Pomodoro sont conservés ; seule la reprise
automatique est neutralisée. Une session en cours dans le fichier est chargée
en pause, sans comptabiliser automatiquement une nouvelle session terminée.

Les sauvegardes de sécurité ne sont pas supprimées automatiquement. Elles
restent sur le même disque et ne remplacent pas une copie vers un autre support.
Les pièces jointes ne sont pas encore prises en charge.

## Exports

- CSV UTF-8 avec BOM, séparateur point-virgule, guillemets échappés et
  neutralisation des principales formules de tableur.
- iCalendar UTF-8, fins de ligne CRLF, échappement et repli RFC 5545.
- Markdown d’une note avec son titre et son texte.

Pas encore d’import CSV/iCalendar, de fusion de sauvegardes ou de synchronisation.

Le JSON est indépendant du système d’exploitation. Le service d’export utilise
un sélecteur d’emplacement sur desktop et le menu natif de partage sur Android/iOS.
Le filtre d’import inclut le type uniforme Apple `public.json`. L’intégration
mobile est ajoutée au code, mais doit être testée sur appareils. Voir le
[mode d’emploi de transfert manuel](manual-transfer.md) pour les étapes et les
limites du partage, du cache temporaire et du remplacement d’un profil.
