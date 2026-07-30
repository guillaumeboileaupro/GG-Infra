# TODO - Publication du démonstrateur GG-Project

Ce fichier liste ce qu'il faut encore fournir ou valider avant d'ouvrir publiquement le démonstrateur.

## 1. Informations nécessaires

- [ ] Confirmer le domaine public du démonstrateur : `demo.gg-project.fr`.
- [ ] Confirmer le domaine public de l'API : `api.demo.gg-project.fr`.
- [ ] Confirmer la machine qui hébergera Docker.
- [ ] Confirmer que cette machine est joignable depuis Internet sur les ports 80 et 443.
- [ ] Confirmer si l'adresse IP publique est fixe ou dynamique.
- [ ] Confirmer si la connexion est derrière un CG-NAT.
- [ ] Fournir l'adresse e-mail utilisée par Let's Encrypt dans `ACME_EMAIL`.
- [ ] Choisir l'adresse e-mail du compte de démonstration.
- [ ] Choisir un mot de passe temporaire pour le compte de démonstration.
- [ ] Définir les fonctionnalités visibles dans le démonstrateur.

## 2. Actions à faire dans OVH ou le gestionnaire DNS

- [ ] Créer un enregistrement `A` pour `demo.gg-project.fr` vers l'adresse IPv4 publique du serveur.
- [ ] Créer un enregistrement `A` pour `api.demo.gg-project.fr` vers la même adresse IPv4.
- [ ] Ajouter les enregistrements `AAAA` uniquement si le serveur dispose d'une IPv6 publique correctement configurée.
- [ ] Attendre la propagation DNS.
- [ ] Vérifier que les deux noms retournent la bonne adresse publique.

## 3. Secrets à créer uniquement sur le serveur

Ne jamais copier ces valeurs dans GitHub, une PR, un message public ou un fichier versionné.

- [ ] `MONGO_INITDB_ROOT_PASSWORD`
- [ ] `REDIS_PASSWORD`
- [ ] `JWT_SECRET`
- [ ] `REFRESH_SECRET`
- [ ] `SESSION_SECRET`
- [ ] `ACME_EMAIL`
- [ ] Mot de passe du compte de démonstration

Les secrets JWT et session doivent être longs, différents et générés aléatoirement.

## 4. Préparation du serveur

- [ ] Installer Docker et le plugin Docker Compose.
- [ ] Vérifier l'espace disque disponible.
- [ ] Vérifier que les ports 80 et 443 ne sont pas utilisés par un autre service.
- [ ] Configurer la redirection des ports 80 et 443 sur la box ou le routeur.
- [ ] Configurer le pare-feu pour n'exposer que les ports nécessaires.
- [ ] Cloner ou mettre à jour les dépôts `GG-Infra`, `GG-API`, `GG-Front` et `GG-Shared`.
- [x] Fusionner la PR `GG-Infra #4`.
- [x] Mettre à jour le pointeur du sous-module `GG-Infra` dans `GG-Project`.

## 5. Configuration du démonstrateur

- [ ] Copier `.env.demo.example` vers `.env.demo` sur le serveur.
- [ ] Renseigner les domaines publics.
- [ ] Renseigner les secrets générés.
- [ ] Vérifier que Google, LinkedIn, SMTP, météo et Vaultwarden restent désactivés.
- [ ] Vérifier que le projet Compose utilisé est `gg-project-demo`.
- [ ] Vérifier que les volumes du démonstrateur sont distincts de ceux de l'instance personnelle.
- [ ] Vérifier que la taille maximale des fichiers est limitée à 10 Mo.
- [ ] Vérifier que seuls les types de fichiers prévus sont acceptés.

## 6. Validation avant démarrage

- [x] Exécuter `docker compose config` avec les fichiers du démonstrateur (validé sur le runner self-hosted avec des valeurs temporaires non secrètes).
- [ ] Vérifier qu'aucune variable obligatoire n'est vide.
- [ ] Vérifier qu'aucun service sensible n'est exposé.
- [ ] Vérifier qu'aucun volume personnel n'est monté.
- [ ] Vérifier que le front pointe vers `https://api.demo.gg-project.fr`.

## 7. Mise en ligne

- [ ] Démarrer la stack avec le script `scripts/demo-up.sh`.
- [ ] Vérifier que tous les conteneurs nécessaires sont sains.
- [ ] Vérifier l'obtention des certificats Let's Encrypt.
- [ ] Vérifier l'accès HTTPS au front.
- [ ] Vérifier l'accès HTTPS à l'API.
- [ ] Vérifier la redirection HTTP vers HTTPS.

## 8. Compte et données de démonstration

- [ ] Créer un compte non administrateur.
- [ ] Utiliser uniquement une adresse dédiée au démonstrateur.
- [ ] Ajouter uniquement des données fictives.
- [ ] Ne jamais importer de photos, fichiers, contacts, e-mails ou CV personnels.
- [ ] Désactiver les fonctions qui ne sont pas prêtes à être montrées.
- [ ] Vérifier qu'un visiteur ne peut pas créer un compte administrateur.

## 9. Tests de sécurité et de fonctionnement

- [ ] Tester la connexion et la déconnexion.
- [ ] Tester les fonctions visibles avec le compte de démonstration.
- [ ] Tester les limites d'envoi de fichiers.
- [ ] Vérifier les en-têtes de sécurité HTTPS.
- [ ] Vérifier les règles CORS.
- [ ] Vérifier les limitations de requêtes.
- [ ] Vérifier que Traefik, Dozzle, MongoDB, Redis et Docker ne sont pas publiquement accessibles.
- [ ] Exécuter les audits réseau et sécurité disponibles dans GG-Project.
- [ ] Vérifier qu'aucun secret n'apparait dans les logs ou les réponses HTTP.

## 10. Remise à zéro et maintenance

- [ ] Tester `scripts/demo-reset.sh` avant l'ouverture publique.
- [ ] Vérifier que la remise à zéro ne touche jamais les volumes personnels.
- [ ] Préparer une procédure de sauvegarde minimale de la configuration.
- [ ] Définir une fréquence de remise à zéro des données de démonstration.
- [ ] Définir une procédure de mise à jour des images et du code.
- [ ] Surveiller l'espace disque, les erreurs et les tentatives abusives.

## Critère d'ouverture publique

Le démonstrateur peut être ouvert uniquement lorsque :

- [ ] les DNS et HTTPS fonctionnent ;
- [ ] les volumes et secrets sont isolés ;
- [ ] le compte utilise uniquement des données fictives ;
- [ ] les services sensibles sont désactivés ou protégés ;
- [ ] la remise à zéro a été testée ;
- [ ] les audits de sécurité et réseau ne signalent aucun blocage critique.
