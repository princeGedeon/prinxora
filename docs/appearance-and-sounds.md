# Apparence et sons

## Cinq palettes complètes

Dans **Paramètres → Cinq palettes, votre ambiance** :

| Palette | Couleurs de départ |
| --- | --- |
| Classique | Ardoise, lavande et vert doux |
| Afro | Indigo, terre cuite et sable, surfaces arrondies et titres à empattements |
| Forêt | Vert forestier et cuivre |
| Océan | Bleu océan et ocre solaire, surfaces plus souples |
| Néo | Violet et turquoise |

Les formes, boutons et titres changent aussi selon le thème ; Néo utilise des
angles plus nets et des titres monospace. Les inspirations naturelles ne prétendent pas représenter toutes les cultures
africaines par une seule esthétique. Chaque palette possède un **mode clair et
un mode sombre**. On peut suivre le système sans changer de palette.

Le choix agit sur les fonds, surfaces, boutons, sélections, champs, états et
graphiques qui utilisent le thème sémantique. Les couleurs de marque du logo
restent identiques pour garder une identité reconnaissable.

**Personnaliser l’accent** accepte un code `#RRGGBB`. Les couleurs effectives
sont dérivées par le moteur Material pour préserver la lisibilité, elles ne sont
donc pas une reproduction aveugle d’une couleur qui rendrait le texte illisible.
Choisir une autre palette efface l’accent personnalisé. Réinitialiser ne modifie
ni les tâches ni les autres préférences.

Riverpod applique les changements immédiatement ; SQLite conserve le choix par
profil. Il est inclus dans la sauvegarde JSON et retrouvé après restauration.
Les tests vérifient un contraste d’au moins 4,5:1 pour les principales paires
texte/fond et texte/bouton des dix combinaisons palette/luminosité.

## Sons du Pomodoro

Dans **Paramètres → Sons du Pomodoro** :

- autoriser les sons ou passer en mode silencieux ;
- choisir **Carillon**, **Boisé** ou **Cristal** ;
- régler le volume de l’application de 0 à 100 % ;
- utiliser **Tester le son** pour vérifier le périphérique et le volume du système.

Chaque sonnerie comprend trois fins de phase distinctes : travail terminé,
pause courte terminée, pause longue terminée. Une pause manuelle, une remise à
zéro ou une tâche cochée ne déclenche pas la sonnerie de fin. La phase suivante
attend toujours un démarrage manuel. Il n’y a pas de son répétitif à chaque clic.

Les neuf fichiers PCM WAV sont synthétisés pour Prinxora par
`dart run tool/generate_sounds.dart`, sans enregistrement externe. Les sources
et les fichiers sont versionnés pour une utilisation hors connexion.

Une panne audio ne bloque pas le minuteur : la prochaine phase et les compteurs
sont conservés, et une erreur lisible est affichée. Les réglages sont propres au
profil ; le lecteur audio de l’ancienne session est libéré au changement.

Test natif manuel pour les développeurs :
`flutter test integration_test/audio_smoke_test.dart -d windows`. Il émet un son
à faible volume et attend l’événement de fin du lecteur. Un événement de lecture
ne garantit pas qu’un haut-parleur physique est audible : vérifier aussi le
périphérique et le mélangeur Windows.

### Limites

Sous Windows, la fenêtre peut être réduite mais le programme doit rester ouvert.
Si le PC dort, l’alerte ne sera pas jouée pendant la veille ; l’état est rattrapé
à la reprise. Sur Android/iOS, les suspensions d’arrière-plan restent à gérer et
à tester sur appareils réels. Pas encore d’alertes application fermée.
Les notifications visuelles se règlent séparément dans
Paramètres (voir [notifications](notifications.md)). Les préférences sonores ne contournent pas le volume système,
le périphérique de sortie, les permissions ou le mode silencieux de l’OS.
