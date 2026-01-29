# Personal Cloud Infra

Infra Docker Compose pour un cloud perso avec Traefik v3, Dozzle, MongoDB, Redis, une API NestJS et un front Angular.

## Prerequis
- Docker
- Docker Compose plugin (commande `docker compose`) ou `docker-compose` v1

> Note : Le build du front utilise la dep priv `personal-cloud-shared` (git+ssh). Activez BuildKit (`export DOCKER_BUILDKIT=1`) et assurez-vous que votre agent SSH a la clef GitHub chargee (`ssh-add -l` ou `ssh-add ~/.ssh/id_rsa`) avant de lancer un `docker compose build`.

## Structure attendue des repos
Le builder s'attend a ce que les repos soient clones au meme niveau :

```
/work
  /personal-cloud-infra
  /personal-cloud-api
  /personal-cloud-front
  /personal-cloud-shared
```

## Demarrage local (HTTP)
1) Copier `.env.example` en `.env` et ajuster les variables.
2) Ajouter les hostnames dans `/etc/hosts` :

```
127.0.0.1 api.localhost app.localhost logs.localhost traefik.localhost mail.localhost
```

3) Lancer :

```
docker compose up -d --build
```

4) Suivre les logs :

```
docker compose logs -f
```

URLs locales :
- http://app.localhost
- http://api.localhost/docs
- http://logs.localhost
- http://traefik.localhost
- http://mail.localhost

## Auth basic optionnelle pour le dashboard Traefik
Par defaut, le dashboard est accessible sans auth. Pour l'activer :

1) Generer un fichier htpasswd :

```
./scripts/gen-basic-auth.sh <user> <password>
```

2) Dans `.env`, definir :

```
TRAEFIK_DASHBOARD_MIDDLEWARE=traefik-auth@file
```

3) Redemarrer Traefik :

```
docker compose up -d --build
```

## Deploiement prod (HTTPS + Let's Encrypt)
1) Definir `ACME_EMAIL` et `DOMAIN_BASE` dans `.env`.
2) Lancer :

```
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build
```

Exemples d'URLs prod :
- https://app.example.com
- https://api.example.com/docs
- https://logs.example.com
- https://traefik.example.com

## Notes securite
- Dozzle monte `/var/run/docker.sock` pour lire les logs Docker. Cela donne un acces eleve a l'hote Docker.
  Recommandations : limiter l'acces au reseau Traefik, activer une auth en amont, et proteger via firewall si expose.
- Ne commitez pas votre `.env` ni de secrets.
- Mailu requiert un vrai domaine pour l'envoi/reception; en local, Roundcube sert surtout pour valider l'interface.

## Details services
- MongoDB persiste via le volume `mongo_data`.
- L'API monte `storage_data` sur `/data` et utilise `STORAGE_BACKEND=localfs`.
- Redis est disponible sur le reseau interne pour les queues/sessions.
- Le worker `photos` genere les thumbnails via BullMQ et les stocke dans `/data/thumbnails`.
- Mailu fournit SMTP/IMAP et Roundcube est expose via Traefik sur `mail.localhost`.

## Config Mailu (dev)
- Renseigner `MAILU_DOMAIN`, `MAILU_HOSTNAMES`, `MAILU_ADMIN_EMAIL`, `MAILU_ADMIN_PASSWORD` dans `.env`.
- Pour un test local, `MAILU_TLS_FLAVOR=notls` est suffisant.

## DNS requis pour la prod (Mailu)
- **MX**: `mail.example.com` (ou l'hote defini dans `MAILU_HOSTNAMES`).
- **A/AAAA**: `mail.example.com` -> IP publique de votre serveur.
- **SPF**: `v=spf1 mx -all` (ajuster si vous avez d'autres expéditeurs).
- **DKIM**: publier la clef DKIM generee par Mailu (admin -> DKIM) dans un enregistrement TXT.
- **DMARC**: `v=DMARC1; p=quarantine; rua=mailto:dmarc@example.com` (ajuster selon vos besoins).
