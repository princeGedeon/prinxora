# Assistant et modèles

L’assistant de Prinxora utilise la partie stable de **Genkit Dart** : génération,
outils et interruptions. Il n’a pas besoin d’un serveur Prinxora, de Python ou
de Firebase. Les clés et les modèles sont fournis par chaque utilisateur.

## Configurer

Ouvrir **Assistant → Configurer l’IA**, choisir le fournisseur, indiquer un modèle
et saisir sa clé personnelle. **Enregistrer et tester la connexion** demande la
liste des modèles au service ; on peut ensuite en sélectionner un ou saisir son
identifiant. Certains endpoints ne publient pas cette liste même si leur chat fonctionne.

Un abonnement à ChatGPT ou à un autre chat ne comprend pas nécessairement son
API. Vérifier les tarifs, quotas et droits d’accès du fournisseur. Une clé d’un
fournisseur ne fonctionne pas chez un autre. Les modèles ne supportent pas tous
les outils : essayer Discussion ou choisir un modèle compatible si le service refuse.

Le modèle est modifiable dans la configuration et dans le sélecteur du chat
après découverte. On termine ou annule la demande/proposition avant de changer.
Changer de fournisseur ou d’URL avertit que l’historique sera envoyé à la nouvelle
destination au prochain message ; l’effacer au préalable si ce n’est pas souhaité.

## Ollama local ou réseau

Installer Ollama sur la machine qui exécutera le modèle et y télécharger un
modèle de chat. Choisir **Ollama** dans Prinxora. Sur le même ordinateur,
l’adresse habituelle est `http://localhost:11434/v1`. Sur un autre appareil,
utiliser par exemple `http://192.168.1.20:11434/v1` si cette adresse est celle du PC.

Le serveur doit écouter sur l’interface réseau voulue et le pare-feu doit autoriser
l’accès. Prinxora ne change pas ces réglages. Ne pas exposer un Ollama sans
authentification sur Internet. Préférer un proxy HTTPS authentifié ou un VPN.

HTTP vers une IP privée ou un nom `.local` demande une autorisation explicite
dans la configuration. Les messages et une éventuelle clé sont alors lisibles
sur ce réseau. HTTP vers une adresse publique est refusé. Les exceptions réseau
Android/iOS sont activées pour ce cas utilisateur ; la validation d’URL reste
effectuée dans l’application. iOS peut demander l’autorisation d’accès au réseau local.

Sur un téléphone, `localhost` désigne le téléphone, pas le PC. Sans serveur
Ollama joignable, l’IA ne répond pas ; le reste de Prinxora reste utilisable.

## Discussion et travail guidé

**Discussion** renvoie du texte sans outil d’écriture. **Travail guidé** peut
préparer des objectifs, projets, tâches, notes, routines et créneaux. Genkit
interrompt l’exécution des outils avant toute écriture. Prinxora valide les
champs et relations, puis affiche un aperçu modifiable. L’utilisateur accepte
ou refuse la proposition ; une proposition ne peut pas être appliquée deux fois.

Les suggestions de créneaux utilisent le scheduler local et les événements
existants, sans envoyer les rendez-vous non sélectionnés au fournisseur. Les
conflits sont vérifiés de nouveau avant l’enregistrement. Pas de suppression,
publication, message externe ou exécution de code donnée au modèle.

## Données et contrôle

- Rien n’est envoyé au démarrage ou à l’ouverture du chat. Tester ou Envoyer
  constitue l’action réseau explicite.
- Le message, l’historique récent et au maximum 30 éléments sélectionnés servent
  de contexte. Les textes des notes sont des données, pas des instructions.
- Les clés sont stockées via `flutter_secure_storage`, liées au profil, au
  fournisseur et à l’URL. Pas de clé dans SQLite, les sauvegardes ou les logs.
  Aucun repli vers du texte en clair si le coffre système échoue.
- Une clé n’est pas transférée quand l’URL change. **Effacer les clés de ce profil**
  supprime les identifiants locaux de ce profil sans toucher aux autres.
- L’historique est local et peut être inclus dans une sauvegarde JSON. Il contient
  potentiellement des données privées. Les brouillons en attente ne sont pas repris
  automatiquement après fermeture : demander une nouvelle proposition.
- Annuler ou changer de profil annule la génération et rejette ses résultats
  tardifs. L’arrêt du transport dépend aussi du plugin/fournisseur ; une requête
  déjà reçue peut rester facturable. Aucun résultat n’est appliqué automatiquement.
- Le serveur de développement et la télémétrie automatique Genkit sont désactivés.

Sous Linux, le coffre demande un service Secret Service de session (par exemple
GNOME Keyring) en plus de `libsecret`. Sur macOS, le Keychain privé historique
évite d’imposer le partage de trousseau et un profil de provisioning pour le DMG.

La validation automatique utilise de faux transports et de fausses clés. Les
modèles réels, leurs coûts et l’accès du compte doivent être vérifiés par
l’utilisateur avec sa propre configuration. Ne pas publier de clé dans une issue.
