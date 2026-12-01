# Transférer ses données d’un appareil à un autre

## Le format à utiliser

**Sauvegarde JSON Prinxora v1**, UTF-8. C’est le format complet et réimportable
du profil : identifiants, objets, relations, dates, préférences et historique des
routines. Il ne contient pas de chemin de base de données spécifique à Windows,
macOS, Linux, Android ou iOS.

SQLite sert au stockage de travail sur chaque appareil ; pour un transfert,
utiliser le JSON, **pas une copie manuelle de SQLite pendant son ouverture**.
CSV, Markdown et `.ics` servent à l’interopérabilité avec d’autres outils, mais
ne remplacent pas la sauvegarde complète. Leur import dans Prinxora n’est pas
encore disponible.

| Format | Utilisation | Chargement dans Prinxora |
| --- | --- | --- |
| JSON Prinxora v1 | Sauvegarde et transfert d’un profil | Oui, remplacement après confirmation |
| CSV | Consulter/analyser dans un tableur | Pas encore |
| Markdown | Réutiliser une note dans un éditeur | Pas encore |
| iCalendar `.ics` | Import manuel dans un calendrier compatible | Pas encore |

## Exporter depuis un ordinateur

1. Ouvrir le profil à transférer.
2. Aller dans **Paramètres → Sauvegardes et exports → Sauvegarder**.
3. Choisir un emplacement et enregistrer le fichier `.json`.
4. Transférer ce fichier par USB, AirDrop, stockage personnel ou autre moyen
   choisi. Prinxora n’envoie rien automatiquement.

## Exporter depuis Android / iPhone / iPad

Le code utilise le même JSON et le menu natif de partage (`share_plus`).
Il reste à valider sur appareils réels : la version Windows ne prouve pas le
fonctionnement natif des téléphones.

1. Ouvrir le bon profil puis **Paramètres → Sauvegarder**.
2. Dans le menu natif, choisir une destination. Sur iOS, utiliser **Enregistrer
   dans Fichiers** si proposé. Sur Android, les destinations dépendent des
   applications installées : choisir un gestionnaire de fichiers ou un moyen de
   transfert capable de recevoir un fichier JSON.
3. Vérifier que le fichier est réellement enregistré et accessible avant de
   fermer la destination. Si Android ne propose aucune application adaptée,
   choisir un autre moyen de transfert ou installer un gestionnaire compatible.

Le système ne transmet pas toujours le résultat final à Prinxora. Le message
indique donc qu’un export a été proposé au menu, **pas qu’une sauvegarde a
forcément été conservée**. Une annulation détectée n’affiche pas de succès.
Les copies temporaires, en clair, restent dans le cache de l’application afin
de ne pas couper la lecture par le destinataire ; celles de plus de 24 heures
sont nettoyées lors d’un export suivant, ou par le système selon sa politique.

## Charger le fichier sur l’autre appareil

Prérequis : disposer d’une version Prinxora fonctionnelle pour cet OS et
compatible avec le format du fichier. Les profils ne sont pas des comptes cloud.

1. Enregistrer le JSON dans un emplacement accessible au sélecteur de fichiers.
2. Ouvrir Prinxora et sélectionner le profil de destination. Pour ne rien
   remplacer dans un profil existant, créer un profil vide et passer son
   questionnaire si nécessaire.
3. Aller dans **Paramètres → Restaurer** et sélectionner le fichier `.json`.
4. Vérifier le nombre d’éléments et les noms des profils **source/destination**.
5. Confirmer. Prinxora sauvegarde d’abord l’état actuel de la destination puis
   restaure le fichier dans une transaction.
6. Vérifier tâches, projets et relations. Le minuteur importé reste arrêté.

Le chargement est explicite depuis Paramètres : l’ouverture d’un JSON depuis
une autre application ou un double-clic dans l’explorateur n’est pas encore
associé automatiquement à Prinxora.

## Règles importantes

- **Remplacement, pas fusion.** Aucun rapprochement automatique entre versions
  modifiées sur plusieurs appareils.
- Un fichier correspond à **un profil**. Le registre de tous les profils,
  avatars et couleurs d’identification n’est pas restauré ; l’identité du profil
  de destination est conservée.
- Pas de synchronisation automatique, pas de serveur et pas d’IA nécessaire.
- Aucun document joint n’est encore géré. Les liens web et chemins écrits dans
  des notes restent du texte et peuvent ne pas être accessibles sur l’autre OS.
- Les dates sont enregistrées en UTC puis affichées dans le fuseau local. Les
  heures affichées peuvent donc changer en voyage ; les routines gardent leurs
  dates civiles de validation.
- Le JSON est **en clair**. Choisir un canal et un emplacement privés. Ne pas
  partager ses données avec un assistant IA ou un tiers sans le vouloir.
- Les clés API ne doivent jamais faire partie des sauvegardes. L’IA et son
  stockage sécurisé ne sont pas encore implémentés dans cette version.
- Formats inconnus, versions futures, relations invalides et fichiers trop
  volumineux (>25 Mo) sont refusés avant remplacement.

Conseil : choisir un appareil principal et faire les transferts l’un après
l’autre. Si l’on modifie les deux appareils en parallèle, sauvegarder les deux
états avant de choisir celui qui remplacera l’autre.
