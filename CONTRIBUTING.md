# Guide de Contribution

## Table des matieres

- [Contexte du projet](#contexte-du-projet)
- [Architecture du monorepo](#architecture-du-monorepo)
- [Prerequis](#prerequis)
- [Installation](#installation)
- [Demarrage](#demarrage)
- [Scripts disponibles](#scripts-disponibles)
- [CLI (`apps/cli`)](#cli-appscli)
- [Jobs et crons](#jobs-et-crons)
- [Infrastructure (OpenTofu)](#infrastructure-opentofu)
- [Procedures de contribution](#procedures-de-contribution)
- [Stack technique](#stack-technique)

---

## Contexte du projet

**Les Bases** (https://lesbases.anct.gouv.fr) est une plateforme collaborative de partage de ressources et communs numeriques a l'echelle nationale, maintenue par l'Incubateur des Territoires (ANCT).

Le projet est structure en [monorepo](https://en.wikipedia.org/wiki/Monorepo) et heberge sur [Scaleway](https://www.scaleway.com). Le deploiement est automatise via [GitHub Actions](https://docs.github.com/actions) : toute fusion sur `main` deploie l'environnement `dev`, puis la production si `dev` a reussi.

Licence : [AGPL-3.0-or-later](./LICENSE)

---

## Architecture du monorepo

### Applications (`apps/`)

| Dossier | Description |
|---------|-------------|
| [web](apps/web) | Application Next.js full-stack (front + back via React Server Components) |
| [cli](apps/cli) | Outils en ligne de commande pour les scripts CI/CD (deploiement, migrations, etc.) |

### Packages (`packages/`)

| Dossier | Description |
|---------|-------------|
| [config](packages/config) | Configuration des services via variables d'environnement |
| [e2e](packages/e2e) | Tests end-to-end avec Cypress |
| [emails](packages/emails) | Templates d'emails (MJML / React) |
| [fixtures](packages/fixtures) | Donnees de test pour le seeding de la base |
| [lint](packages/lint) | Configuration des regles de linting |
| [storybook](packages/storybook) | Bibliotheque de composants UI |
| [test](packages/test) | Configuration Jest (tests unitaires et integration) |
| [ui](packages/ui) | Composants et utilitaires generiques de la [stack](https://github.com/inclusion-numerique/stack) |

### Orchestration

- **pnpm** : gestionnaire de paquets et orchestration des taches du monorepo (workspaces, `pnpm -r`)

---

## Prerequis

- [Git](https://git-scm.com/)
- [Node.js](https://nodejs.org/) 24, dans la version de `.nvmrc` (recommandation : utiliser [nvm](https://github.com/nvm-sh/nvm))
- [pnpm](https://pnpm.io/) 12.x
- [Docker](https://www.docker.com/) et Docker Compose (optionnel mais recommande)
- [PostgreSQL](https://www.postgresql.org/) (optionnel si Docker est utilise)

---

## Installation

### 1. Cloner le depot

```bash
git clone git@github.com:inclusion-numerique/la-base.git
cd la-base
```

### 2. Installer la bonne version de Node

```bash
nvm use
```

### 3. Installer les dependances

```bash
pnpm install
```

### 4. Configurer les variables d'environnement

```bash
cp .env.dist .env
```

Editez le fichier `.env` selon vos besoins. Les variables principales sont :

| Variable | Description |
|----------|-------------|
| `DATABASE_URL` | Connexion PostgreSQL principale |
| `MIGRATION_DATABASE_URL` | Connexion PostgreSQL legacy |
| `NEXTAUTH_SECRET` | Cle de chiffrement des sessions |
| `NEXTAUTH_URL` | URL de callback d'authentification |
| `SMTP_SERVER` / `SMTP_PORT` | Serveur SMTP (MailDev en dev) |
| `S3_HOST` / `UPLOADS_BUCKET` | Stockage objet (MinIO en dev) |
| `NEXT_PUBLIC_SENTRY_DSN` | DSN Sentry (monitoring) |

La liste exhaustive est disponible dans [.env.dist](.env.dist).

### 5. Demarrer les services Docker

```bash
pnpm docker:start
```

Cela demarre :

| Service | Port | Description |
|---------|------|-------------|
| PostgreSQL (principal) | `5433` | `postgresql://la-base:password@localhost:5433/la-base` |
| PostgreSQL (legacy) | `5435` | `postgresql://la-base:password@localhost:5435/la-base-legacy` |
| MinIO (S3) | `9000` (API) / `9001` (Console) | Stockage objet compatible S3 (`minioadmin/minioadmin`) |
| MailDev | `1080` (Web) / `1025` (SMTP) | Interception des emails (`mailuser/mailpassword`) |

### 6. Initialiser la base de donnees

```bash
pnpm db:init
```

### 7. Charger les fixtures (optionnel)

```bash
pnpm fixtures:load
```

Deux utilisateurs de test sont disponibles :

- **Jean-Michel Sans Rien** : `user.les.bases+sans+rien@gmail.com`
- **Jean-Michel Avec Tout** : `user.les.bases+avec+tout@gmail.com`

> Lors de la connexion en dev, un "Magic link" apparait dans la console Next.js.

---

## Demarrage

### Lancer uniquement l'application web

```bash
pnpm start:web
```

- Web : http://localhost:3000

### Lancer web + storybook

```bash
pnpm dev
```

- Web : http://localhost:3000
- Storybook : http://localhost:6006

---

## Scripts disponibles

### Developpement et build

| Commande | Description |
|----------|-------------|
| `pnpm dev` | Lance web + storybook en mode developpement |
| `pnpm start:web` | Lance uniquement l'app web sur http://localhost:3000 |
| `pnpm build` | Build des applications `cli` et `web` |
| `pnpm -F web build:analyze` | Build web avec analyse du bundle |

### Base de donnees

| Commande | Description |
|----------|-------------|
| `pnpm db:init` | Genere le client Prisma et applique les migrations |
| `pnpm prisma:generate-migration <nom>` | Cree une nouvelle migration a partir du schema Prisma |
| `pnpm fixtures:load` | Charge les donnees de test dans la base |

### Docker

| Commande | Description |
|----------|-------------|
| `pnpm docker:start` | Demarre les conteneurs (BDD, mail, MinIO) |
| `pnpm docker:stop` | Arrete les conteneurs |
| `pnpm docker:reset` | Reset complet : stop, suppression volumes, redemarrage, re-init BDD |

### Tests

| Commande | Description |
|----------|-------------|
| `pnpm test` | Tests unitaires Jest (tout sauf e2e) |
| `pnpm test:integration` | Tests d'integration (necessite Docker) |
| `pnpm test:e2e` | Tests end-to-end Cypress |
| `pnpm -F storybook test-storybook` | Tests des composants Storybook |

### Qualite de code

| Commande | Description |
|----------|-------------|
| `pnpm lint` | Linting avec Biome |
| `pnpm format` | Formatage avec Prettier (`*.ts`, `*.tsx`, `*.md`, `*.css`) |
| `pnpm tsc` | Verification de types TypeScript |

### Infrastructure

| Commande | Description |
|----------|-------------|
| `pnpm with-env tofu -chdir=infrastructure <commande>` | Exécute OpenTofu sur l'infrastructure d'un environnement (voir `infrastructure/README.md`) |

### Utilitaires

| Commande | Description |
|----------|-------------|
| `pnpm cli` | Execute l'application CLI (scripts de deploiement) |
| `pnpm scw` | Execute des commandes Scaleway CLI |
| `pnpm clean` | Supprime `node_modules` a la racine |
| `pnpm clean:workspaces` | Supprime `node_modules` dans tous les workspaces |
| `pnpm with-env` | Execute une commande avec les variables d'environnement chargees |

---

## CLI (`apps/cli`)

L'application CLI (`pnpm cli <commande>`) fournit un ensemble de commandes pour l'automatisation, le deploiement et l'administration de la plateforme. Elle est construite avec [Commander.js](https://github.com/tj/commander.js).

### Deploiement

| Commande | Description |
|----------|-------------|
| `deployment:check-status <url>` | Verifie la sante d'un deploiement (endpoint `/health` + validite de la page d'accueil) |

### Domaine metier

| Commande | Description |
|----------|-------------|
| `domain:add-conseillers-numeriques-to-bases` | Ajoute les conseillers numeriques aux bases (follows + membres) |
| `domain:remove-inactive-conseillers-numeriques` | Supprime les comptes conseillers numeriques auto-crees et inactifs |
| `domain:untrusted-users-report` | Lecture seule : compte les ressources et collections qui passent en noindex faute d'auteur de confiance, et les bases sans membre de confiance (invitation acceptee). Option `--views-only-since <date>` |

### GitHub Deployments

| Commande | Description |
|----------|-------------|
| `github:deployment:create <branch>` | Cree un deploiement GitHub (production si `main`, sinon transient) |
| `github:deployment:update <id> <state> [-u url] [-l log] [-d desc]` | Met a jour le statut d'un deploiement GitHub |
| `github:deployment:deactivate <branch>` | Desactive tous les deploiements GitHub d'une branche |

### Infrastructure Scaleway

| Commande | Description |
|----------|-------------|
| `infrastructure:create <resource> <names> [--dry-run]` | Cree les ressources Scaleway manquantes (`database` ou `container`) |
| `infrastructure:delete-preview <branches>` | Supprime les environnements de preview (declenche le workflow GitHub Actions `Remove ephemeral environment`) |
| `infrastructure:inventory` | Outil interactif pour visualiser et nettoyer l'infrastructure (branches, conteneurs, BDD, buckets S3) |

### Variables d'environnement et secrets

| Commande | Description |
|----------|-------------|
| `dotenv:from-infrastructure` | Ajoute au `.env` les outputs OpenTofu de l'environnement (`infrastructure/outputs.json`) |
| `dotenv:from-secrets` | Recupere tous les secrets du Vault Scaleway et les ajoute au `.env` |
| `dotenv:add-next-public <namespace> [--local]` | Ajoute les variables `NEXT_PUBLIC_*` au `.env` |
| `infrastructure:vars-from-env [web\|project]` | Genere `infrastructure/.tfvars.json` (`web`, par defaut) ou `infrastructure/project/.tfvars.json` a partir des variables d'environnement |
| `secrets:list` | Liste tous les noms de secrets disponibles |
| `secrets:get <name>` | Recupere la valeur d'un secret |
| `secrets:database:setup <namespace>` | Cree le secret de mot de passe BDD d'un namespace (`DATABASE_PASSWORD_<NAMESPACE>`, un par preview) |
| `secrets:database-password <namespace>` | Recupere le mot de passe BDD d'un namespace |
| `secrets:database:delete <namespace>` | Supprime le secret de mot de passe BDD d'une preview (jamais `main` ni `dev`) ; appele par **Remove ephemeral environment** |

### Execution de jobs

| Commande | Description |
|----------|-------------|
| `job:execute <name> [data]` | Execute un job en local (directement dans le processus) |
| `job:api:execute <name> [data] [--deployment main\|dev\|branch]` | Execute un job via l'API (`POST /api/jobs`, authentifie par `x-api-token`) |

### Stockage et sauvegardes

| Commande | Description |
|----------|-------------|
| `s3:recycle-orphaned-files [options]` | Identifie et supprime les fichiers S3 orphelins. Options : `--prefix`, `--include-legacy`, `--threshold-months` (defaut: 3), `--delete` (dry-run par defaut), `--batch-size` |
| `storage-migration:migrate` | Migre les fichiers des buckets par environnement vers un bucket unifie avec prefixes (idempotent) |
| `backup:locally-restore-latest-main [options]` | Restaure localement la derniere sauvegarde de la BDD main. Options : `-d <date>` (YYYY-MM-DD), `-l` (utiliser un backup deja telecharge), `--list`, `-t <type>` (weekly, daily, hourly) |

### Sentry

| Commande | Description |
|----------|-------------|
| `sentry:delete-environment-issues <environment>` | Supprime les issues Sentry d'un environnement (interdit pour `main`) |

---

## Jobs et crons

### Systeme de jobs

Les jobs sont des taches executables definies dans `apps/web/src/jobs/`. Chaque job possede un schema de validation Zod et un executeur. Ils peuvent etre declenches de 3 facons :

1. **Cron Scaleway** : declenchement automatique programme (production uniquement)
2. **CLI locale** : `pnpm cli job:execute <nom> [payload]`
3. **API** : `POST /api/jobs` avec header `x-api-token` (duree max : 10 min)

### Jobs disponibles

| Job | Description | Payload |
|-----|-------------|---------|
| `backup-database` | Sauvegarde de la base de donnees | `{ databaseName: string, type: "weekly" \| "daily" \| "hourly" }` |
| `account-inactivity` | Verification et traitement des comptes inactifs | aucun |
| `monthly-newsletter-news-feed` | Envoi de la newsletter mensuelle | aucun |
| `import-contacts-to-brevo` | Import des contacts vers Brevo (execution manuelle uniquement) | aucun |

### Crons en production

Les crons sont configures via des **Container Cron** Scaleway et ne s'executent que sur l'environnement `main` (production).

| Cron | Planning | Description |
|------|----------|-------------|
| Sauvegarde horaire | `0 * * * *` | Backup BDD toutes les heures |
| Sauvegarde quotidienne | `0 0 * * *` | Backup BDD chaque jour a minuit (UTC) |
| Sauvegarde hebdomadaire | `0 0 * * 0` | Backup BDD chaque dimanche a minuit (UTC) |
| Newsletter mensuelle | `0 8 1 * *` | Envoi le 1er du mois a 8h (UTC) |
| Inactivite des comptes | `0 9 * * *` | Verification quotidienne a 9h (UTC) |

Les sauvegardes sont stockees dans le bucket S3 `backups`. On peut les restaurer localement via :

```bash
# Lister les sauvegardes disponibles
pnpm cli backup:locally-restore-latest-main --list

# Restaurer la derniere sauvegarde hebdomadaire
pnpm cli backup:locally-restore-latest-main -t weekly

# Restaurer la sauvegarde d'une date specifique
pnpm cli backup:locally-restore-latest-main -d 2025-01-15
```

---

## Infrastructure (OpenTofu)

L'infrastructure est decrite en HCL dans `infrastructure/`, executee avec [OpenTofu](https://opentofu.org) 1.13 et deployee sur **Scaleway** (region `fr-par`). Pour lire un plan en local, installer [OpenTofu](https://opentofu.org/docs/intro/install/) 1.13 et suivre `infrastructure/README.md`.

### Architecture a deux stacks

L'infrastructure est divisee en deux stacks :

#### 1. `infrastructure/project/` (ressources partagees)

Contient les ressources communes a tous les environnements :

```
infrastructure/project/
├── Compute
│   ├── ContainerNamespace        # Namespace pour les conteneurs serverless
│   └── RegistryNamespace         # Registre Docker (la-base-web-app)
│
├── Base de donnees
│   └── RdbInstance                # PostgreSQL 14 manage (db-pro2-xxs)
│       ├── Haute disponibilite activee
│       ├── Stockage : 30 Go SBS_15K
│       ├── Chiffrement au repos
│       ├── Sauvegardes auto (quotidienne, hebdomadaire, mensuelle)
│       └── 500 connexions max
│
├── Stockage objet
│   ├── ObjectBucket (uploads)         # Fichiers uploades (CORS active)
│   ├── ObjectBucket (legacy-uploads)  # Bucket de migration v1
│   └── ObjectBucket (backups)         # Sauvegardes BDD
│
├── Email transactionnel
│   └── TemDomain                 # Scaleway TEM (SPF, DKIM, DMARC)
│
├── DNS (DomainRecord)
│   ├── NS     → ns0.dom.scw.cloud, ns1.dom.scw.cloud
│   ├── A      → IP maildev
│   ├── CNAME  → app web, email (imap, smtp, webmail), CDN uploads, DKIM Brevo
│   ├── MX     → mx.ox.numerique.gouv.fr
│   └── TXT    → SPF, DKIM, DMARC, verification Brevo
│
├── Monitoring
│   └── CockpitToken              # Token d'authentification conteneurs (Cockpit lui-meme est active hors OpenTofu, Grafana passe par IAM)
│
└── Secrets
    ├── Secret                    # Scaleway Secret Manager
    └── SecretVersion             # Versioning des secrets
```

#### 2. `infrastructure/` (ressources par branche/environnement)

Decrit en HCL et deploye avec OpenTofu pour chaque environnement (`main`, `dev`, previews), voir `infrastructure/README.md` :

```
infrastructure/
├── Container                     # Conteneur serverless de l'app web
├── ContainerDomain               # Mapping domaine personnalise
├── RdbDatabase                   # Base de donnees dediee a l'environnement
├── RdbUser                       # Utilisateur BDD dedie
├── RdbPrivilege                  # Droits d'acces BDD
├── DomainRecord                  # Enregistrement DNS pour le sous-domaine
├── ObjectBucket                  # Bucket uploads de l'environnement
└── ContainerCron (main uniquement)
    ├── Sauvegarde horaire
    ├── Sauvegarde quotidienne
    ├── Sauvegarde hebdomadaire
    ├── Envoi des newsletters
    └── Verification d'inactivite des comptes
```

### Differences par environnement

| | Main (production) | Dev / Preview |
|---|---|---|
| **Domaine** | lesbases.anct.gouv.fr |
| **Conteneurs** | 2 a 3 instances | 0 a 1 instance (s'eteint au repos) |
| **CPU / Memoire** | 1120 mVCPU / 3072 Mo | 560 mVCPU / 2048 Mo |
| **Email** | Brevo + Scaleway TEM | MailDev |
| **SMTP** | smtp.tem.scw.cloud:587 | maildev.lesbases.anct.gouv.fr |
| **Jobs planifies** | Actifs (sauvegardes, newsletters) | Desactives |
| **Donnees** | Production | Dump de main + fixtures |

### Backend Terraform

L'etat Terraform est stocke dans un bucket S3 Scaleway : `la-base-terraform-state`, sous la cle `la-base-web-<namespace>.tfstate` pour chaque environnement et `la-base-project.tfstate` pour le stack projet.

### Deploiement du stack projet

Le workflow **Infrastructure project** se lance a la main sur `main` : il planifie le stack projet et publie le plan dans le resume du run. Avec l'option `apply`, il applique ensuite le plan, apres approbation sur l'environnement `infrastructure-approval` si le plan change autre chose que les marques de sensibilite. Voir `infrastructure/project/README.md`.

### CI/CD (GitHub Actions)

Les workflows sont dans `.github/workflows` :

1. **CI** (a chaque push sur une branche prefixee et sur `main`, ou elle tient a jour la couverture de reference et les captures Chromatic)
   - Lint et verification de types
   - Tests unitaires et d'integration, couverture envoyee a Coveralls
   - Deploiement du Storybook sur Chromatic
   - Plan OpenTofu de `dev` et de la production quand la branche modifie `infrastructure/` (`infrastructure-plan.reusable.yml`)

2. **Release** (a chaque fusion dans `main`)
   - Build des images de `dev` et de la production en parallele, poussees sur le registre Scaleway (`build.reusable.yml`)
   - Plan OpenTofu de `dev` et de la production pendant les builds : si un plan change autre chose que les marques de sensibilite du state, le deploiement de cet environnement attend une approbation sur l'environnement GitHub `infrastructure-approval`
   - Deploiement de l'environnement `dev`, puis de la production si `dev` a reussi (`deploy.reusable.yml`)
   - Hors production : import du dump de la production, migrations et fixtures ; en production : migrations
   - Elagage du registre Scaleway apres la production (`infrastructure:prune-registry --apply`) : images des branches disparues supprimees, 10 derniers tags de `main` et 5 de `dev` conserves
   - Apres la production : [semantic-release](https://semantic-release.gitbook.io/) calcule la version a partir des commits conventionnels, met a jour `CHANGELOG.md` et `package.json`, ecrit le commit `chore(release)` sur `main` avec la GitHub App des Bases (seul acteur autorise a contourner le ruleset de `main`), par l'API de GitHub, avec [ghcommit](https://github.com/planetscale/ghcommit), pour que GitHub le signe, pose le tag et publie la release GitHub

3. **Preview** (sur les pull requests portant le label `preview`)
   - Poser le label `preview` sur une PR deploie sa branche, avec les memes briques que **Release**
   - Chaque push sur la PR redeploie la preview
   - Retirer le label, ou fermer la PR, detruit la preview

4. **Remove ephemeral environment** (appele par **Preview**, ou a la main avec le nom de la branche)
   - Destruction de l'infrastructure de la branche (`tofu destroy`), suppression de son image dans le registre, desactivation de ses deploiements, suppression de son environnement GitHub (GitHub App des Bases) et des issues Sentry de l'environnement
   - Jamais `dev` ni `main`

5. **Dependency Review** (sur chaque pull request)

6. **Infrastructure project** (a la main, sur `main`)
   - Plan du stack projet, puis, avec l'option `apply`, approbation sur `infrastructure-approval` si le plan change vraiment l'infrastructure et application du plan approuve
   - La CI planifie aussi le stack projet quand une branche modifie `infrastructure/project/`

7. **Node.js vulnerabilities** (chaque jour, et sur une PR qui change l'image de l'application)
   - Compare la version de Node.js de l'image a la base de failles de Node.js avec [is-my-node-vulnerable](https://github.com/nodejs/is-my-node-vulnerable), et echoue si elle est vulnerable ou en fin de vie
   - GitHub previent par e-mail l'auteur du dernier changement de son planning ; le correctif est la PR « Node.js » de Renovate

### Montees de dependances

[Renovate](https://docs.renovatebot.com), configure dans `renovate.json`, propose chaque samedi les montees de paquets npm, d'actions GitHub, d'images Docker et d'OpenTofu, apres la meme quarantaine de 15 jours que pnpm. Les versions mineures et correctives de Node.js font exception : elles portent ses correctifs de securite, et arrivent dans une PR a part, sans attendre. Ses PR passent toute la CI et se relisent comme les autres ; aucune n'est fusionnee automatiquement.

Aucun paquet n'echappe en permanence a la quarantaine. Un correctif de securite plus recent s'ajoute a `minimumReleaseAgeExclude`, dans `pnpm-workspace.yaml`, pour sa seule version exacte (`paquet@1.2.3`), puis s'en retire une fois les 15 jours passes.

---

## Procedures de contribution

### Branches

- Creer les branches a partir d'une version a jour de `main`
- Prefixer avec : `build/`, `chore/`, `ci/`, `docs/`, `feat/`, `fix/`, `perf/`, `refactor/`, `revert/`, `style/` ou `test/` ; Renovate cree les siennes sous `renovate/`
- Ref : [Conventional Commits](https://kapeli.com/cheat_sheets/Conventional_Commits.docset/Contents/Resources/Documents/index)

### Commits

- Les messages de commit doivent suivre la specification [Commits Conventionnels](https://www.conventionalcommits.org/fr)
- Ils sont verifies par `commitlint` (configuration `@commitlint/config-conventional`) : en local par le hook `commit-msg`, installe par `pnpm install`, et en CI par le check « Lint commits » sur tous les commits de la branche depuis `main` (`pnpm lint:commit`)
- Les commits doivent etre signes
- Les PR se fusionnent dans `main` par « Squash and merge » : le titre de la PR devient le message du commit, il suit donc lui aussi la specification Commits Conventionnels, et le corps reprend les messages des commits de la PR ; le check « Lint PR title » le verifie

### Workflow de contribution

1. Creer une branche : `git checkout -b feat/ma-fonctionnalite`
2. Commiter : `git commit -m "feat: ajoute ma fonctionnalite"`
3. Pousser : `git push origin feat/ma-fonctionnalite`
4. Ouvrir une Pull Request vers `main`

### Deploiement

La fusion d'une branche dans `main` deploie automatiquement l'environnement `dev`, puis la production. Pour tester une branche avant sa fusion, poser le label `preview` sur sa PR.

### Incidents de securite

Tout incident de securite, ou toute vulnerabilite decouverte, se signale et se traite selon la [Procedure de Reponse et Signalement des Incidents de Securite (PRIS)](https://docs.numerique.gouv.fr/docs/e8f1a2d1-3a6c-4e52-9ffd-639d772e76e7/). Le document est reserve aux agents : il s'ouvre apres connexion a Docs. Pour un signalement externe, voir [SECURITY.md](./SECURITY.md).

---

## Stack technique

### Langages et frameworks

- [TypeScript](https://www.typescriptlang.org/) - Langage principal
- [React](https://react.dev/) 19 - Bibliotheque UI avec Server Components
- [Next.js](https://nextjs.org/) 15 - Framework full-stack
- [tRPC](https://trpc.io/) - API type-safe
- [Prisma](https://www.prisma.io/) - ORM TypeScript / PostgreSQL
- [Zod](https://zod.dev/) - Validation de schemas

### UI et design

- [DSFR](https://www.systeme-de-design.gouv.fr/) - Systeme de Design de l'Etat
- [React DSFR](https://github.com/codegouvfr/react-dsfr) - Integration React du DSFR
- [TipTap](https://tiptap.dev/) - Editeur de texte riche
- [Recharts](https://recharts.org/) - Visualisation de donnees
- [Remix Icon](https://remixicon.com/) - Icones
- [Framer Motion](https://www.framer.com/motion/) - Animations

### Backend et services

- [NextAuth.js](https://next-auth.js.org/) - Authentification
- [ProConnect](https://proconnect.gouv.fr/) - Authentification gouvernementale
- [Nodemailer](https://nodemailer.com/) + [MJML](https://mjml.io/) - Emails transactionnels
- [Brevo](https://www.brevo.com/) - Service d'email
- [Friendly Captcha](https://friendlycaptcha.com/) - CAPTCHA

### Infrastructure et deploiement

- [Scaleway](https://www.scaleway.com/) - Hebergement cloud
- [OpenTofu](https://opentofu.org/) - Infrastructure as Code (HCL)
- [Docker](https://www.docker.com/) - Conteneurisation
- [GitHub Actions](https://docs.github.com/actions) - CI/CD

### Qualite et monitoring

- [Biome](https://biomejs.dev/) - Linter et formateur
- [Prettier](https://prettier.io/) - Formatage de code
- [Jest](https://jestjs.io/) - Tests unitaires et integration
- [Cypress](https://www.cypress.io/) - Tests end-to-end
- [Storybook](https://storybook.js.org/) - Documentation de composants
- [Sentry](https://sentry.io/) - Monitoring d'erreurs
- [Matomo](https://matomo.org/) - Analytics
- [Cockpit / Grafana](https://www.scaleway.com/en/cockpit/) - Observabilite infrastructure
