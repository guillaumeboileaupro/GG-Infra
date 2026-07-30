# Démonstrateur public GG-Project

Cette pile publie une instance séparée de GG-Project sur `https://demo.gg-project.fr` et son API sur `https://api.demo.gg-project.fr`.

Elle ne doit jamais réutiliser les volumes, comptes ou secrets de l'instance personnelle.

## Protections intégrées

- projet Compose imposé: `gg-project-demo`;
- volumes Docker séparés grâce au nom de projet Compose;
- coffre de mots de passe désactivé dans le front;
- intégrations Google, LinkedIn, SMTP, météo et Vaultwarden désactivées;
- stockage limité à un espace de démonstration;
- taille d'envoi limitée à 10 Mo;
- formats d'envoi limités aux images JPEG/PNG, texte et PDF;
- worker désactivé par défaut;
- dashboard Traefik non routé sur un domaine public;
- remise à zéro protégée par deux garde-fous.

## DNS

Créer les enregistrements suivants vers l'adresse publique du serveur:

- `demo.gg-project.fr`;
- `api.demo.gg-project.fr`.

Les ports TCP 80 et 443 doivent arriver sur Traefik.

## Configuration

Depuis `GG-Infra`:

```bash
cp .env.demo.example .env.demo
```

Remplacer toutes les valeurs `CHANGE_ME` par des secrets aléatoires forts. Le fichier `.env.demo` ne doit jamais être commité.

Générer aussi le fichier d'authentification du dashboard Traefik si nécessaire:

```bash
bash scripts/gen-basic-auth.sh <utilisateur> <mot-de-passe>
```

## Validation de la configuration

```bash
ENV_FILE="$PWD/.env.demo" docker compose \
  --env-file "$PWD/.env.demo" \
  -f docker-compose.yml \
  -f docker-compose.prod.yml \
  -f docker-compose.demo.yml \
  config --quiet
```

## Démarrage

```bash
bash scripts/demo-up.sh
```

Après le premier démarrage, créer uniquement un compte contenant des données fictives. Ne jamais importer de sauvegarde ou de volume provenant de l'instance personnelle.

## Remise à zéro

La commande suivante supprime uniquement les volumes du projet `gg-project-demo`, puis reconstruit la démonstration:

```bash
bash scripts/demo-reset.sh
```

Elle refuse de s'exécuter si `COMPOSE_PROJECT_NAME` et `DEMO_RESET_CONFIRM` ne valent pas tous les deux `gg-project-demo`.

## Avant ouverture au public

- vérifier `https://demo.gg-project.fr` et `https://api.demo.gg-project.fr`;
- exécuter les audits réseau et sécurité du dépôt principal;
- créer un compte de démonstration sans rôle administrateur;
- ajouter uniquement des fichiers et informations fictifs;
- tester la remise à zéro;
- surveiller les volumes, journaux, limites CPU/RAM et tentatives de connexion.
