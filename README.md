# pimp_mycat — Base de configuration Mistral + astuces Vibe au quotidien

Ce projet rassemble deux choses :

1. **Une base complète et commentée pour bien configurer Mistral dans Vibe** (clé API, providers, modèles, `config.toml`, hooks, agents, skills) — des fichiers prêts à l'emploi, copiables dans `~/.vibe/`.
2. **Un guide des trucs et astuces pour rendre Vibe opérationnel et pertinent au quotidien** — commandes, raccourcis, workflows et bonnes pratiques issus de la documentation officielle.

## Sommaire

> 👉 **Commencer par [INTRODUCTION.md](INTRODUCTION.md)** : toutes les lignes de commande
> pour installer Vibe, se connecter à Mistral (**abonnement = sign-in navigateur via
> `vibe --setup`, sans clé API** — ou clé API en alternative), installer **green-vibe**
> et les **skills communautaires** (caveman, deep-research, challenge-my-thinking, structured-extraction…).

### Guides (`docs/`)

| Guide | Contenu |
|---|---|
| [01 — Installation et première clé](docs/01-installation-premiere-cle.md) | Installer Vibe, obtenir sa clé API Mistral, la placer au bon endroit |
| [02 — Configurer Mistral](docs/02-configurer-mistral.md) | `VIBE_HOME`, `.env`, providers, modèles, variables d'environnement |
| [03 — Configuration avancée](docs/03-configuration-avancee.md) | `config.toml` complet commenté, hooks, agents, skills, MCP, connecteurs, dossiers de confiance |
| [04 — Astuces et usage quotidien](docs/04-astuces-quotidien.md) | Slash commands, raccourcis clavier, mentions `@`, sessions, policies d'approbation, goals, loops, worktrees… |
| [05 — Skills communautaires](docs/05-skills-communautaires.md) | caveman, deep-research, challenge-my-thinking, structured-extraction : apports + commandes d'installation |
| [06 — Registre agentskills.io](docs/06-agentskills-io.md) | frontend-design, deep-research, excalidraw, sql-optimization, refactor, seo-audit via le CLI `npx skills` |

### Fichiers prêts à l'emploi (`config/`)

| Fichier | Destination | Rôle |
|---|---|---|
| [`config/config.toml.example`](config/config.toml.example) | `~/.vibe/config.toml` | Configuration complète commentée (modèles, comportement, outils, sessions) |
| [`config/hooks.toml.example`](config/hooks.toml.example) | `~/.vibe/hooks.toml` | Hooks utiles (lint, garde-fous, notifications) |
| [`config/env.example`](config/env.example) | `~/.vibe/.env` | Modèle de fichier de clés (à remplir soi-même, jamais versionné) |

### Exemples réutilisables (`examples/`)

- `examples/agents/` — profils d'agents personnalisés à copier dans `~/.vibe/agents/`
- `examples/prompts/` — prompts réutilisables (`/nom-du-prompt`) dans `~/.vibe/prompts/`
- `examples/skills/` — exemple de skill dans `~/.vibe/skills/<nom>/SKILL.md`

### Installation rapide

```bash
./scripts/install.sh          # guidé, avec sauvegardes
./scripts/install.sh --dry-run  # voir ce qui serait fait sans rien toucher
./scripts/install-skills.sh    # installe les 4 skills communautaires (caveman, deep-research, …)
./scripts/agentskill.sh        # installe 9 skills recommandés (frontend-design, seo-audit, prompt-library, bash-linux, mistral-security-basics, …)
```

> **Règle d'or de sécurité** : ne jamais lire, afficher ou écrire `~/.vibe/.env` avec un outil — ce fichier contient les clés API. On l'édite à la main, et on ne le commit nulle part.

## Philosophie

- **Configuration explicite > magie** : tout est en TOML lisible et commenté.
- **Sécurité par défaut** : dossiers de confiance, policies d'approbation, allowlists de commandes, hooks de garde-fous.
- **Productivité quotidienne** : chaque astuce du guide 04 est actionnable immédiatement.
