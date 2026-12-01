# Notifications système

Ouvrir **Paramètres → Notifications système**, activer l’option puis autoriser
Prinxora si le système le demande. Utiliser **Tester une notification** et vérifier
les réglages de notifications de Windows ainsi que le mode Ne pas déranger.

Les options sont conservées par profil et désactivées par défaut. Deux catégories :

- fin du travail, de la pause courte ou de la pause longue du Pomodoro ;
- échéances de tâches dans les cinq prochaines minutes, vérifiées toutes les
  30 secondes tant que le programme est ouvert.

Un journal local conserve les occurrences récentes pour ne pas afficher plusieurs
fois la même échéance. Modifier l’échéance permet un nouveau rappel. Les tâches
terminées/archivées et les vieux retards ne provoquent pas d’alertes. Les titres
de tâches sont masqués par défaut ; le nom du profil permet d’identifier l’espace.

Les bannières sont silencieuses pour ne pas doubler les sons du Pomodoro. Le
volume et les sonneries se règlent dans **Sons du Pomodoro**. Les deux fonctions
sont indépendantes : on peut garder le son sans bannière, ou l’inverse.

## Limites de cette version

Prinxora doit rester ouverte, même réduite sous Windows. Pas encore de service
de fond ni de planification de notifications application fermée. Le système peut
suspendre l’application sur mobile et masquer les bannières avec Ne pas déranger.
Après une restauration de sauvegarde, réactiver les notifications sur l’appareil
cible : l’autorisation n’est pas transférée par JSON.

Le setup Windows est un installateur Inno Setup, pas un MSIX. Le plugin permet
l’affichage mais certaines fonctions d’annulation/historique Windows demandent
une identité de package MSIX. Les bannières déjà présentes ne sont donc pas
garanties effacées après changement de profil. Leur titre indique le profil.
L’application ne marque jamais une tâche comme terminée depuis une bannière.

Les tests automatiques contrôlent les permissions, catégories, déduplications
et dates sans émettre d’alertes. Le test d’intégration natif envoie une seule
notification de test sans contenu personnel ; son retour ne garantit pas que
Windows n’a pas masqué la bannière.
