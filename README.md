# pimp_mycat

**Base complète pour configurer Mistral dans [Mistral Vibe](https://mistral.ai) + mode d'emploi pour un usage quotidien efficace.**

Ce dépôt fournit :

1. **une configuration prête à l'emploi et commentée** (authentification, modèles, `config.toml`, hooks, agents, exemples de skills) à copier dans `~/.vibe/` ;
2. **des guides pas à pas** (installation → configuration → astuces CLI) ;
3. **des scripts d'installation** qui posent tout ça proprement, avec sauvegardes ;
4. **une sélection de skills communautaires** (13 skills) avec leurs commandes d'installation exactes.

Tout est en français, chaque commande est copiable-collable telle quelle.

---

## 🚀 Démarrage rapide (5 étapes)

```bash
# 1. Installer Vibe CLI
uv tool install --python 3.14 mistral-vibe
vibe --version

# 2. Se connecter à Mistral
vibe --setup          # abonnement Le Chat : sign-in navigateur, AUCUNE clé API requise
# alternative compte développeur : éditer ~/.vibe/.env à la main avec MISTRAL_API_KEY=...

# 3. Récupérer cette base et l'installer (sauvegardes .bak automatiques)
git clone https://github.com/gridboy/pimp_mycat.git && cd pimp_mycat
./scripts/install.sh --dry-run   # prévisualiser
./scripts/install.sh             # installer config.toml, hooks, agents, exemples

# 4. Installer green-vibe (plugin Numérique Responsable, 312 règles)
git clone https://github.com/Institut-du-Numerique-Responsable/green-vibe.git /tmp/green-vibe
cd /tmp/green-vibe && ./scripts/install.sh     # puis /reload-plugins et /plugins dans Vibe

# 5. Installer les skills communautaires (13 skills)
cd ~/pimp_mycat
./scripts/install-skills.sh      # 4 skills via gh skill (caveman, deep-research, ...)
./scripts/agentskill.sh          # 9 skills via npx skills (frontend-design, seo-audit, ...)
```

**Vérification** : `vibe -p "Dis bonjour."` répond ; dans Vibe, `/skills` liste les skills, `/plugins` montre green-vibe, `/config` permet d'ajuster. Détails : [INTRODUCTION.md](INTRODUCTION.md).

---

## 📖 Les guides (`docs/`)

| # | Guide | Ce qu'on y apprend |
|---|---|---|
| 01 | [Installation et connexion à Mistral](docs/01-installation-premiere-cle.md) | Installer Vibe, `VIBE_HOME`, **abonnement (sign-in navigateur)** ou clé API, vérification |
| 02 | [Configurer Mistral](docs/02-configurer-mistral.md) | Provider, modèles/alias/thinking/prix, variables `VIBE_*`, MCP, connecteurs, `vibe config schema` |
| 03 | [Configuration avancée](docs/03-configuration-avancee.md) | `config.toml` complet, dossiers de confiance, `AGENTS.md`, policies d'approbation, permissions d'outils, hooks, agents, skills, sessions |
| 04 | [Astuces et usage quotidien](docs/04-astuces-quotidien.md) | Les 10 slash commands indispensables, raccourcis clavier, mentions `@`, sessions (`-c`/`--resume`/`--worktree`), sécurité, gestion du contexte et des coûts |
| 05 | [Skills communautaires (gh skill)](docs/05-skills-communautaires.md) | caveman, deep-research, challenge-my-thinking, structured-extraction : apports + commandes + alternative manuelle |
| 06 | [Registre agentskills.io](docs/06-agentskills-io.md) | frontend-design, deep-research, excalidraw-diagram-generator, sql-optimization, refactor, seo-audit, prompt-library, bash-linux, mistral-security-basics : table handle → commande |

## ⚙️ Configuration prête à l'emploi (`config/`)

| Fichier | Destination | Contenu |
|---|---|---|
| [`config.toml.example`](config/config.toml.example) | `~/.vibe/config.toml` | Modèle actif, provider Mistral, modèles (alias, thinking, prix, vision), comportement (timeouts, compaction), outils (allowlist bash), sessions, UI — tout est commenté |
| [`hooks.toml.example`](config/hooks.toml.example) | `~/.vibe/hooks.toml` | Lint en `post_agent`, garde-fou `pre_tool` strict (bloque `rm -rf` etc.), notification, injection de contexte au démarrage |
| [`env.example`](config/env.example) | `~/.vibe/.env` | **Modèle uniquement** : à remplir à la main, uniquement si vous utilisez une clé API (inutile avec un abonnement) |

## 🧩 Exemples réutilisables (`examples/`)

| Dossier | Destination | Contenu |
|---|---|---|
| `examples/agents/` | `~/.vibe/agents/` | `reviewer.toml` (revue de code), `explore.toml` (sous-agent lecture seule) |
| `examples/prompts/` | `~/.vibe/prompts/` | `review-pr.md` — prompt `/review-pr` de revue de pull request |
| `examples/skills/` | `~/.vibe/skills/<nom>/` | `exemple-skill/SKILL.md` — modèle de skill (frontmatter + instructions) |
| `examples/hooks/` | `~/.vibe/hooks/` | `guard-dangerous.py` — script du hook de garde-fou référencé par `hooks.toml.example` |

## 🛠️ Scripts (`scripts/`)

| Script | Usage | Effet |
|---|---|---|
| [`install.sh`](scripts/install.sh) | `./scripts/install.sh [--dry-run] [--force]` | Copie config/hooks/agents/prompts/skills d'exemple vers `~/.vibe/` (sauvegarde `.bak`, ne touche jamais `.env`) |
| [`install-skills.sh`](scripts/install-skills.sh) | `./scripts/install-skills.sh [--dry-run]` | Installe 4 skills via `gh skill install … --agent mistral-vibe --scope user` |
| [`agentskill.sh`](scripts/agentskill.sh) | `./scripts/agentskill.sh [--dry-run] [nom-du-skill]` | Installe 9 skills via `npx skills add … -g -a mistral-vibe` (+ 1 via `gh skill`) |

Pré-requis : `gh` (≥ 2.90, commande `gh skill`) et/ou Node.js (`npx`) selon le script.

## 🧠 Les 13 skills recommandés

**Via `gh skill`** (`./scripts/install-skills.sh`) : `caveman` (réponses terses, −75 % de tokens), `deep-research` (rapports sourcés), `challenge-my-thinking` (stress-test socratique), `structured-extraction` (données structurées localisées à la source).

**Via `npx skills` / agentskills.io** (`./scripts/agentskill.sh`) : `frontend-design`, `deep-research`, `excalidraw-diagram-generator`, `sql-optimization`, `refactor`, `seo-audit`, `prompt-library`, `bash-linux`, `mistral-security-basics`.

Liste détaillée avec apports et commandes : [docs/05](docs/05-skills-communautaires.md) et [docs/06](docs/06-agentskills-io.md). Explorer d'autres skills : `npx skills find "code review"`.

## 🔒 Règles de sécurité (à lire avant d'installer)

- **Jamais** lire/afficher/écrire `~/.vibe/.env` avec un outil : on l'édite à la main, on ne le commit nulle part (`.gitignore` du dépôt l'exclut de toute façon).
- **Abonnement** → `vibe --setup` + sign-in navigateur ; tokens dans le keyring système (`VIBE_TOKEN_STORE=keyring|file|memory`).
- Dossiers de confiance (`/trusted-folders`) : aucune config projet `.vibe/` ne s'exécute hors confiance ; en CI utiliser `vibe --trust -p "…"`.
- Ne pas activer `bypass_tool_permissions` / `auto-approve` au quotidien ; allowlister plutôt (`[tools.bash] allowlist_extra`).
- Inspecter le `SKILL.md` d'un skill tiers avant installation (`gh skill preview OWNER/REPO skill`).

## 🗺️ Philosophie

- **Explicite > magique** : tout est en TOML lisible et commenté.
- **Sûr par défaut** : confiance, policies d'approbation, allowlists, hooks de garde-fous.
- **Utile chaque jour** : chaque astuce du guide 04 s'applique immédiatement.

## 🤝 Contribuer

Issues et PRs bienvenues sur [github.com/gridboy/pimp_mycat](https://github.com/gridboy/pimp_mycat). Historique propre : commits signés gridboy uniquement.
