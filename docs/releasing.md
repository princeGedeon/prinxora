# Livrer Prinxora

## Workflow

Le workflow est dans `.github/workflows/prinxora.yml` **à la racine du dépôt
Prinxora indépendant**. Il détecte aussi un sous-dossier `pilotresearch/` si le
projet est réutilisé dans un dépôt parent.

- Push/pull request concernant Prinxora : formatage, analyse et tests sous
  Windows, compilation, archive portable, installateur et SHA-256 en artifacts.
- Tag `v0.2.0` : mêmes contrôles puis GitHub Release avec les fichiers construits
  avec succès : Windows, APK de test Android, Linux tar.gz/deb, macOS ZIP/DMG.
  Les jobs non-Windows sont isolés : leur échec est indiqué et ne bloque pas une
  release Windows réussie. Un fichier absent n’est pas annoncé comme disponible.
  La release est publiée dès que Windows réussit ; les assets supplémentaires
  sont ajoutés après la fin des jobs Android/macOS/Linux.
- Exécution manuelle : construction Windows sans publication de release.

Avant un tag, modifier `version` dans `pubspec.yaml` et vérifier que la partie
avant `+` correspond exactement au tag sans `v`. Le workflow refuse un écart.
Seuls les tags provenant de la branche principale doivent être créés par les
mainteneurs. Les permissions d’écriture sont limitées au job de publication.

## Windows

L’installateur identifie **Prince Gedeon GUEDJE** comme éditeur/auteur et affiche
`https://princegedeon.github.io/` comme site de l’éditeur et lien de support.
Le nom du produit reste **Prinxora**. Ce champ descriptif n’est pas une signature
Authenticode : il ne remplace pas un certificat d’éditeur vérifié par Windows.

Le packaging est configuré pour Inno Setup **6.7.4**. Pour un compilateur installé
hors du chemin standard, passer `-InnoCompiler "chemin/ISCC.exe"` à
`tool/package_windows.ps1`. Le script conserve aussi la génération de l’archive
portable si le compilateur n’est pas disponible.

Flutter 3.50.1 et le lockfile sont utilisés. Le script de packaging conserve
toutes les ressources, les native assets SQLite et les bibliothèques du build.
Il copie aussi le runtime MSVC redistribuable de Visual Studio lorsqu’il existe.
Inno Setup produit un installateur par utilisateur. Les données sont stockées
hors du répertoire d’installation et ne sont pas supprimées par le désinstalleur.

Les binaires sont non signés. Authenticode nécessite un certificat et une
gestion des secrets qui ne sont pas configurés ici. Tester l’installation,
lancement hors ligne et restauration sur une machine propre avant publication.
Les workflows GitHub ne peuvent être déclarés validés avant un vrai run distant.

## Plateformes suivantes

`prinxora-portability.yml` ajoute une validation **manuelle** macOS/Linux depuis
GitHub Actions, avec archives natives et SHA-256 en artifacts après réussite.
Ces jobs ne bloquent pas les releases Windows et ne sont pas déclarés validés
avant un premier run distant. La signature/notarisation macOS n’est pas configurée.

1. Android : tests émulateur/appareil, adaptateur d’export, icône/identifiant
   définitifs et clé de signature durable ; ensuite APK et AAB.
2. iOS : runner macOS/Xcode, identifiant, équipe Apple, certificats et profils ;
   compilation non signée possible mais pas d’IPA installable universel.
3. Linux : compilation native, tests de stockage et packaging AppImage/deb selon
   les distributions ciblées.

Les runners de ces plateformes existent dans le projet, mais aucun asset mobile
ou Linux n’est promis dans la release Windows actuelle. Pas de fausse IPA ni
d’APK de production signé avec une clé debug.

## Sécurité CI

Ne pas ajouter de données personnelles à Git. Les PR ne reçoivent pas de secrets.
Les dépendances applicatives sont résolues avec le lockfile. Les actions GitHub
sont référencées par leur version majeure ; avant ouverture à des contributions
externes, verrouiller aussi leurs commits SHA et organiser leur mise à jour.
