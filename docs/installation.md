# Installer Prinxora

**Auteur : Prince Gedeon GUEDJE — https://princegedeon.github.io/**

## État des plateformes

Les [releases GitHub](https://github.com/princeGedeon/prinxora/releases) contiennent
uniquement les assets des jobs réussis. Vérifier la liste réelle avant de suivre
une procédure : un asset absent signifie que sa construction n’a pas abouti ou
n’a pas encore terminé. Les logs sont disponibles dans l’onglet Actions.

| Système | État actuel |
| --- | --- |
| Windows x64 | Compilation locale vérifiée ; installateur Inno Setup et archive portable |
| macOS | Runner et icônes ajoutés, droits de fichiers configurés ; compilation/test à effectuer sur Mac |
| Linux | Runner, icône et entrée de menu préparés ; compilation/test à effectuer sous Linux |
| Android | Runner et icônes présents, partage de fichiers ajouté ; test réel à effectuer |
| iOS / iPadOS | Runner et icônes présents, sélecteur JSON et partage ajoutés ; test sur Mac/appareil à effectuer |

La présence du code ne garantit pas que toutes les plateformes fonctionnent sur
tous les appareils. Seul Windows est compilé et validé localement à ce stade.
Les formats de sauvegarde sont communs ; les binaires sont spécifiques à l’OS
et à l’architecture. **Un EXE Windows ne fonctionne ni sur Mac ni sous Linux.**

## Windows : installation normale

1. Obtenir `Prinxora-<version>-windows-x64-setup.exe` dans `dist/`, ou dans les
   assets d’une release GitHub une fois celle-ci publiée.
2. Vérifier la provenance du fichier et, si fourni, son SHA-256.
3. Enregistrer ses saisies et fermer l’ancienne fenêtre Prinxora.
4. Lancer l’installateur. L’éditeur descriptif est **Prince Gedeon GUEDJE** ;
   le produit est **Prinxora**. Pas de droits administrateur requis par défaut.
5. Choisir le raccourci facultatif, terminer et ouvrir Prinxora.

Le binaire n’est pas signé Authenticode : le nom d’éditeur descriptif ne signifie
pas qu’il est vérifié par Microsoft. N’ignorez pas un avertissement pour un
fichier dont la provenance est inconnue.

### Version portable

Extraire **toute** l’archive `Prinxora-<version>-windows-x64.zip`, puis lancer
`prinxora.exe` depuis le dossier extrait. Ne pas déplacer l’EXE seul. « Portable »
décrit le programme : les données restent dans le répertoire utilisateur de
support de l’OS, et non à côté de l’EXE. Leur chemin figure dans Paramètres.

## macOS : comment l’obtenir et l’installer

### Option GitHub Actions, sans compiler sur son propre Mac

Une fois ce code poussé vers un dépôt GitHub avec les workflows à sa racine :
ouvrir **Actions → Prinxora macOS and Linux validation → Run workflow**, choisir
`macos` ou `both`, puis attendre la réussite. Télécharger l’artifact macOS,
extraire le ZIP d’artifact puis le ZIP contenant `Prinxora.app`, et copier
l’application dans Applications. Vérifier l’architecture indiquée dans le nom.
Le build n’est pas notarisé. Ce workflow est préparé, mais n’a pas encore été
exécuté sur GitHub : il peut nécessiter des corrections liées aux runners/plugins.

Si le job macOS réussit, télécharger le **DMG ou ZIP macOS** de la release.
Ouvrir le DMG et glisser **Prinxora.app** vers Applications, ou extraire le ZIP
et copier l’application complète dans Applications. Ne pas utiliser un setup EXE.
À défaut d’asset disponible, il faut compiler sur **un Mac**. Flutter et Xcode ne sont pas requis chez les
utilisateurs d’une application déjà compilée.

### Compiler sur son Mac

Installer Xcode, terminer son initialisation et installer Flutter **3.50.1**
avec Dart **3.14.0**. Ajouter CocoaPods si `flutter doctor` le demande pour les
plugins utilisés, puis exécuter dans le dossier contenant `pubspec.yaml` :

```bash
flutter doctor -v
flutter pub get --enforce-lockfile
flutter analyze
flutter test
flutter build macos --release
open build/macos/Build/Products/Release
```

Le résultat attendu est `Prinxora.app`. Copier cette **application complète**
dans `/Applications` ou `~/Applications`, puis l’ouvrir depuis le Finder.
Compiler pour l’architecture du Mac ; ne pas supposer qu’un build Intel et un
build Apple Silicon sont interchangeables. Vérifier les architectures incluses
avant de distribuer une application annoncée comme universelle.

Pour archiver un build déjà validé sur Mac :

```bash
mkdir -p dist
ditto -c -k --sequesterRsrc --keepParent \
  build/macos/Build/Products/Release/Prinxora.app \
  dist/Prinxora-macos.zip
```

Une distribution publique confortable nécessite une signature Developer ID et
la notarisation Apple ; elles ne sont pas configurées. Pour son propre build
ou une source vérifiée uniquement, utiliser les mécanismes d’autorisation
macOS dans Réglages système → Confidentialité et sécurité si nécessaire.
**Ne désactivez pas Gatekeeper globalement.**

## Linux

Le même workflow manuel permet de choisir `linux` et d’obtenir une archive
native en artifact **si le job réussit**. Il ne publie pas automatiquement une
release et ne dispense pas de tester sur la distribution cible.

Si le job Linux réussit, un **deb Ubuntu 24.04 x64** et une archive tar.gz sont
proposés. Pour le deb, depuis le dossier contenant le fichier :

```bash
sudo apt install ./Prinxora-0.1.0-linux-amd64.deb
prinxora
```

Ce paquet dépend de glibc >=2.39 et n’est pas destiné aux distributions plus
anciennes ou non Debian. L’archive doit aussi être compatible avec les
bibliothèques système ; elle n’efface pas cette contrainte. Il n’y a pas d’AppImage
universelle. À défaut d’asset compatible, compiler sur la distribution cible,
avec Flutter 3.50.1 et ses dépendances desktop. Exemple de prérequis Ubuntu/Debian :

```bash
sudo apt-get update
sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev libstdc++-12-dev libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev
flutter doctor -v
flutter pub get --enforce-lockfile
flutter test
flutter build linux --release
```

Le chemin est généralement `build/linux/x64/release/bundle/` (adapter pour une
autre architecture). Tester le dossier complet sur la machine cible :

```bash
./build/linux/x64/release/bundle/prinxora
```

Pour une distribution manuelle après validation :

```bash
mkdir -p dist
tar -czf dist/Prinxora-linux-x64.tar.gz -C build/linux/x64/release/bundle .
```

Sur la machine destinataire, créer un **nouveau dossier vide**, y extraire
l’archive puis lancer `./prinxora`. Conserver `lib/`, `data/` et `share/`.
GTK, les bibliothèques système et la compatibilité glibc restent nécessaires :
une archive Linux n’est pas un exécutable universel pour toutes les distributions.

Pour l’intégration au menu, placer le dossier à un emplacement stable, mettre
son exécutable sur le PATH, puis copier l’entrée `.desktop` fournie vers
`~/.local/share/applications/` et `data/prinxora.png` vers
`~/.local/share/icons/hicolor/512x512/apps/io.github.princegedeon.prinxora.png`
(redimensionner l’image si nécessaire). Cette intégration reste à vérifier sur
les environnements desktop ciblés.

## Android

L’asset **`Prinxora-0.1.0-android-test.apk`**, lorsque le job réussit, est un APK
de test signé avec une clé debug, pas un APK de production Google Play. Le
télécharger sur le téléphone, autoriser ponctuellement l’installation depuis
la source choisie, ouvrir le fichier puis confirmer l’installation. Pas besoin
de Flutter chez l’utilisateur. Tester ensuite stockage, export et sons sur appareil.

La clé debug d’un runner CI peut changer entre deux builds. Si Android refuse une
mise à jour pour signature différente, sauvegarder d’abord les données en JSON
avant toute désinstallation : désinstaller supprime les données locales de l’app.
Une signature de production durable reste nécessaire avant distribution pérenne.

Pour le développement, Android SDK,
Java 17 compatible et l’outillage demandé par `flutter doctor` sont nécessaires.
Le package de partage utilise AGP >=8.12.1 et Gradle >=8.13 ; le projet généré
avec Flutter 3.50.1 doit être vérifié contre ces exigences lors du build Android.

```bash
flutter devices
flutter run -d IDENTIFIANT_ANDROID
```

Un futur APK signé pourra être installé avec l’autorisation Android appropriée.
Une clé de signature de production durable doit être configurée avant une
distribution pérenne. Le réglage debug du template n’est pas une signature de
production. Ne pas installer un APK dont la source est inconnue.

## iPhone / iPad

Un EXE, un APK ou un fichier de sauvegarde n’installe pas l’application iOS.
Le build nécessite macOS/Xcode ; l’exécution sur appareil nécessite une
configuration de signature adaptée. Ouvrir le projet iOS dans Xcode, sélectionner
l’équipe et le bundle identifier, puis vérifier la signature et lancer sur
l’appareil. Pour les utilisateurs finaux, TestFlight/App Store ou un autre canal
autorisé doit être préparé. Aucun IPA universel installable n’est promis ici.

## Mettre à jour sans perdre ses données

Faire une sauvegarde JSON, fermer Prinxora, puis remplacer/mettre à jour le
programme sans toucher au répertoire de support utilisateur. Ne changez pas
les identifiants de bundle/stockage entre versions sans prévoir une migration.
Le premier profil reprend l’ancienne base Windows à son emplacement existant.

Voir [Transférer manuellement les données](manual-transfer.md).
