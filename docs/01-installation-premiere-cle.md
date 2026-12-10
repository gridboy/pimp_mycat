# 01 — Installation et première clé API Mistral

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

## Obtenir sa clé API Mistral

1. Se connecter sur [console.mistral.ai](https://console.mistral.ai) (sign-in navigateur possible via l'onboarding de Vibe).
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

## Placer la clé API — la seule bonne méthode

Éditer **à la main** le fichier `~/.vibe/.env` :

```bash
$EDITOR ~/.vibe/.env
```

Contenu :

```dotenv
MISTRAL_API_KEY=ta-cle-api-mistral
```

Ce fichier est chargé au démarrage et ses valeurs sont injectées dans l'environnement. **Ne jamais le lire, l'afficher, le copier ou le commiter** — aucun outil (Vibe compris) ne doit y accéder. Un modèle de fichier est fourni dans [`config/env.example`](../config/env.example).

## Vérifier que tout fonctionne

```bash
vibe -p "Dis bonjour en une phrase."
```

Si la clé est valide, Vibe répond. En interactif, `/whoami` affiche l'utilisateur, le workspace et le plan Mistral connectés.

## Premier lancement interactif

```bash
vibe
```

À la première ouverture d'un dossier inconnu, Vibe demande si le dossier est **de confiance** (les dossiers non confiance n'exécutent aucune config projet `.vibe/`). Voir le guide 03 pour gérer ça proprement.
