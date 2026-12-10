# 01 — Installation et connexion à Mistral (abonnement ou clé API)

## Installer Vibe CLI

Installation via `uv` (recommandé, Python 3.14 requis) :

```bash
uv tool install --python 3.14 mistral-vibe
```

Vérifier l'installation :

```bash
vibe --version
```

Mettre à jour (Vibe ne se met jamais à jour silencieusement ; la commande vérifie et propose) :

```bash
vibe update        # équivalent à vibe --check-upgrade
```

Autres points d'entrée : `vibe --setup` relance l'onboarding, `vibe -p "texte"` exécute en mode programmatique (one-shot).

## Se connecter à Mistral — deux méthodes

### Méthode recommandée avec un abonnement : sign-in navigateur (Le Chat)

Si vous avez un **abonnement** (plan chat, ex. via Le Chat), aucune clé API n'est
nécessaire : Vibe s'authentifie par le navigateur.

```bash
vibe --setup        # onboarding interactif
# → méthode d'auth : "Launch browser" → connexion sur console.mistral.ai
```

Les tokens OAuth sont stockés dans le **keyring du système** (ou fichier `0600`
sur les machines headless — réglable via `VIBE_TOKEN_STORE=keyring|file|memory`).
Dans la session, `/whoami` affiche l'utilisateur, le workspace et le plan connectés.

### Méthode alternative : clé API (compte développeur / usage API)

1. Se connecter sur [console.mistral.ai](https://console.mistral.ai).
2. Créer une clé API dans la section **API keys**.
3. La placer dans `~/.vibe/.env` (voir ci-dessous).

## Où vont les choses : `VIBE_HOME`

Par défaut, toute la configuration utilisateur vit dans `~/.vibe/` :

```
~/.vibe/
  config.toml          # configuration (créé au premier réglage sauvegardé)
  hooks.toml           # hooks utilisateur
  .env                 # clés API et secrets (dotenv) — JAMAIS lu/édité par un outil
  vibehistory          # historique des prompts
  trusted_folders.toml # dossiers de confiance
  agents/              # agents personnalisés (*.toml)
  prompts/             # prompts personnalisés (*.md)
  skills/              # skills utilisateur (SKILL.md par dossier)
  plugins/             # plugins utilisateur
  logs/                # vibe.log + sessions
```

On peut déplacer ce répertoire avec la variable d'environnement `VIBE_HOME`.

## Placer la clé API (méthode alternative uniquement) — la seule bonne méthode

Éditer **à la main** le fichier `~/.vibe/.env` :

```bash
$EDITOR ~/.vibe/.env
```

Contenu :

```dotenv
MISTRAL_API_KEY=ta-cle-api-mistral
```

Ce fichier est chargé au démarrage et ses valeurs sont injectées dans l'environnement. **Ne jamais le lire, l'afficher, le copier ou le commiter** — aucun outil (Vibe compris) ne doit y accéder. Un modèle de fichier est fourni dans [`config/env.example`](../config/env.example).

> Avec un **abonnement**, ce fichier n'est pas nécessaire : le sign-in navigateur
> fournit l'authentification (et le catalogue de modèles fonctionne aussi avec le sign-in).

## Vérifier que tout fonctionne

```bash
vibe -p "Dis bonjour en une phrase."
```

Vibe répond dès que l'authentification est valide (sign-in navigateur ou clé API).
En interactif, `/whoami` affiche l'utilisateur, le workspace et le plan Mistral connectés.

## Premier lancement interactif

```bash
vibe
```

À la première ouverture d'un dossier inconnu, Vibe demande si le dossier est **de confiance** (les dossiers non confiance n'exécutent aucune config projet `.vibe/`). Voir le guide 03 pour gérer ça proprement.
