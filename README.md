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
1) Creer `.env` (non versionne) et ajuster les variables.
2) Option recommandee: creer aussi `.env.local` (specifique machine locale).
3) Ajouter les hostnames dans `/etc/hosts` :

```
127.0.0.1 api.localhost app.localhost logs.localhost traefik.localhost mail.localhost vault.localhost
```

4) Lancer :

```
docker compose up -d --build
```

5) Suivre les logs :

```
docker compose logs -f
```

URLs locales :
- http://app.localhost
- http://api.localhost/docs
- http://logs.localhost
- http://traefik.localhost
- http://mail.localhost
- http://localhost:8222 (Vaultwarden local direct)

Le demarrage local via la racine du repo utilise explicitement:
- `personal-cloud-infra/.env.local` si present
- sinon `personal-cloud-infra/.env`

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

## OVH DNS setup
Pour un domaine OVH `gg-project.<tld>`, creer les enregistrements DNS suivants:

1) `A` (et `AAAA` si IPv6) pour le front:
- `gg-project.<tld>` -> IP publique du serveur Docker

2) `A` (et `AAAA`) pour l'API:
- `api.gg-project.<tld>` -> meme IP publique

3) Optionnel:
- `traefik.gg-project.<tld>` -> IP publique du serveur (dashboard Traefik protege)
- `logs.gg-project.<tld>` -> IP publique du serveur (Dozzle, profil `ops`)

Important:
- Ne pas coder l'IP en dur dans le repo.
- Laisser la propagation DNS se terminer avant de lancer l'emission ACME.
- Si IP dynamique: utiliser un DDNS (DuckDNS ou OVH DynHost). Aucun changement de code n'est requis.

## Deploiement prod OVH (HTTPS + Let's Encrypt)
1) Creer `personal-cloud-infra/.env.prod` avec les valeurs de production.
2) Renseigner au minimum:
- `DOMAIN_BASE=gg-project.<tld>`
- `ACME_EMAIL=adresse-valide@domaine`
- secrets JWT/session forts
- `FRONTEND_BASE_URL=https://gg-project.<tld>`
- `API_BASE_URL=https://api.gg-project.<tld>`
- `GOOGLE_REDIRECT_URI=https://api.gg-project.<tld>/auth/google/callback`
3) Generer un mot de passe Traefik dashboard (optionnel mais recommande):

```
./personal-cloud-infra/scripts/gen-basic-auth.sh <user> <password>
```

4) Depuis la racine du repo:

```
make up-prod
```

Vaultwarden n'est plus lance par defaut dans cette pile prod.
Pour l'activer explicitement :

```bash
make password-manager-up-prod
# ou
COMPOSE_PROFILES=vault make up-prod
```

Routing choisi en production (URL unique):
- Frontend: `https://gg-project.<tld>`
- API principale: `https://api.gg-project.<tld>` (host-based)
- Alias de compatibilite: `https://gg-project.<tld>/api/*` (path-based `stripPrefix`)

Effets prod:
- HTTP -> HTTPS automatique
- certificats Let's Encrypt automatiques (HTTP-01)
- headers de securite appliques au niveau Traefik
- dashboard Traefik expose uniquement en HTTPS + basic auth

Le mode prod est declenche uniquement via `make up-prod`.
Le mode local (`make up`) reste en HTTP pour ne pas casser le developpement.
Le coffre Vaultwarden fait exception : en prod il passe derriere le profil Compose `vault`.

## Self-hosting avec Freebox (preparation)

Objectif: preparer maintenant, deploiement plus tard sans refactor.

Freebox (quand le serveur maison sera pret):
- rediriger TCP 80 -> hote Docker (Traefik HTTP)
- rediriger TCP 443 -> hote Docker (Traefik HTTPS)
- conserver `make up` pour le local, utiliser `make up-prod` uniquement pour le domaine

DNS OVH:
- `gg-project.fr` -> IP publique domicile
- `api.gg-project.fr` -> meme IP
- `vault.gg-project.fr` -> meme IP (coffre mots de passe)

Note IP publique / CG-NAT:
- cette architecture suppose une IP joignable depuis internet
- si la ligne est en CG-NAT, demander une IPv4 publique (mode full-stack Free) avant mise en prod
- IP dynamique compatible via DuckDNS ou OVH DynHost

## Notes securite
- Dozzle monte `/var/run/docker.sock` pour lire les logs Docker. Cela donne un acces eleve a l'hote Docker.
  Recommandations : limiter l'acces au reseau Traefik, activer une auth en amont, et proteger via firewall si expose.
- Le projet utilise un proxy Docker restreint (`docker-proxy`) pour eviter de monter directement le socket Docker dans `api`/`worker`.
- Des limites anti-abus sont actives:
  - limites CPU/RAM/PIDs sur services critiques (`api`, `worker`, `photo-ai`, `front`)
  - conteneurs en mode `read_only` + `no-new-privileges` + `cap_drop: ALL` quand possible
  - rate-limit Traefik (`global-ratelimit`, `api-ratelimit`) + limite de requetes en vol (`req-inflight`)
- Pour verifier la posture de securite runtime:

```
make security-audit
make domain-dns-check
make network-exposure-check
```

- Verification prod centralisee:
  - [docs/security/NETWORK_PROD_VERIFICATION.md](/home/gboileau/GG-Project/docs/security/NETWORK_PROD_VERIFICATION.md)

- En production, Traefik applique des options TLS strictes (`traefik/dynamic/tls-options.yml`)
  sur tous les routeurs `websecure` (minimum TLS 1.2 + SNI strict).

- Ne commitez pas votre `.env` ni de secrets.
- Ne commitez pas `.env.local` ni `.env.prod`.
- Mailu requiert un vrai domaine pour l'envoi/reception; en local, Roundcube sert surtout pour valider l'interface.

## Details services
- MongoDB persiste via le volume `mongo_data`.
- L'API monte `storage_data` sur `/data` et utilise `STORAGE_BACKEND=localfs`.
- Redis est disponible sur le reseau interne pour les queues/sessions.
- Le worker `photos` genere les thumbnails via BullMQ et les stocke dans `/data/thumbnails`.
- Mailu fournit SMTP/IMAP et Roundcube est expose via Traefik sur `mail.localhost`.
- Vaultwarden (Bitwarden compatible) persiste via `vaultwarden_data`.

## Password manager (Vaultwarden)

Option recommandee maison: Vaultwarden self-host.

Variables utiles (`.env.local` / `.env.prod`):
- `VAULTWARDEN_DOMAIN` (URL publique du coffre)
- `VAULTWARDEN_ADMIN_TOKEN` (token admin longue duree, 32+ chars, uniquement si la console admin est explicitement activee)
- `VAULTWARDEN_DISABLE_ADMIN_TOKEN` (`true` recommande en prod tant que la console admin n'est pas necessaire)
- `VAULTWARDEN_SIGNUPS_ALLOWED` (`false` recommande en prod)
- `VAULTWARDEN_INVITATIONS_ALLOWED` (`true` recommande pour onboarding controle)
- `VAULTWARDEN_WEBAUTHN_RP_ID` (passkeys/WebAuthn RP ID)
- `VAULTWARDEN_WEBAUTHN_RP_NAME` (label passkeys)
- `VAULTWARDEN_WEBAUTHN_RP_ORIGIN` (origin WebAuthn, ex: `https://vault.<domain>`)

Commandes:

```bash
# local
make password-manager-up
make password-manager-logs
make password-manager-down

# prod
make password-manager-up-prod
make password-manager-logs-prod
make password-manager-down-prod

# hardening
make password-manager-policy-audit
make password-manager-backup-key-init
make password-manager-backup-encrypted
make password-manager-backup-cron
make password-manager-restore-test
make password-manager-restore-cron
make password-manager-monitor
make password-manager-monitor-cron
make password-manager-fail2ban
make password-manager-rotate-secrets
make password-manager-admin-review
make password-manager-admin-review-cron
```

Routing:
- local: acces direct `http://localhost:8222`
- prod: `https://vault.${DOMAIN_BASE}`
- reseau isole coffre: `${COMPOSE_PROJECT_NAME}_vault`

## Redondance disques (anti-perte)
- Volumes NAS utilises: `storage_disk1`, `storage_disk2`, `storage_data`.
- Variables a renseigner dans `.env*`:
  - `STORAGE_REDUNDANCY_ENABLED=true`
  - `STORAGE_REDUNDANCY_PRIMARY_VOLUME=disk1`
  - `STORAGE_REDUNDANCY_MIRROR_VOLUMES=disk2,local`
  - `STORAGE_REDUNDANCY_MIN_DISKS=2` (active la redondance seulement si assez de disques detectes)
- Commandes:
  - `make storage-disks-detect` (detecte le nombre de disques/volumes disponibles)
  - `make storage-redundancy-sync` (miroir actif primaire -> miroirs)
  - `make storage-redundancy-verify` (controle d'integrite)
  - `make storage-redundancy-repair target=disk1 source=disk2` (reconstruction d'un disque)
  - `make storage-redundancy-cron` (sync periodique + verification nocturne)

## Config Mailu (dev)
- Renseigner `MAILU_DOMAIN`, `MAILU_HOSTNAMES`, `MAILU_ADMIN_EMAIL`, `MAILU_ADMIN_PASSWORD` dans `.env`.
- Pour un test local, `MAILU_TLS_FLAVOR=notls` est suffisant.

## DNS requis pour la prod (Mailu)
- **MX**: `mail.example.com` (ou l'hote defini dans `MAILU_HOSTNAMES`).
- **A/AAAA**: `mail.example.com` -> IP publique de votre serveur.
- **SPF**: `v=spf1 mx -all` (ajuster si vous avez d'autres expéditeurs).
- **DKIM**: publier la clef DKIM generee par Mailu (admin -> DKIM) dans un enregistrement TXT.
- **DMARC**: `v=DMARC1; p=quarantine; rua=mailto:dmarc@example.com` (ajuster selon vos besoins).
