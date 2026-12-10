# 03 — Configuration avancée : config.toml, hooks, agents, skills, confiance

Ce guide couvre tout ce qui se règle dans `~/.vibe/` au-delà du provider et des modèles. Un fichier complet et commenté est fourni : [`config/config.toml.example`](../config/config.toml.example).

## 1. Les deux niveaux de configuration

| Niveau | Fichier | Quand l'utiliser |
|---|---|---|
| Utilisateur | `~/.vibe/config.toml` | Préférences globales (modèle, thème, outils) |
| Projet | `.vibe/config.toml` | Spécifique à un dépôt — **chargé uniquement si le dossier est de confiance** |

Le projet surcharge l'utilisateur. Ordre de découverte des skills : `skill_paths` → `.vibe/skills/` → `.agents/skills/` → `~/.vibe/skills/` → `~/.agents/skills/`.

## 2. Dossiers de confiance (sécurité)

Vibe n'exécute **aucune** configuration projet (`.vibe/`, `AGENTS.md` projet, hooks projet) dans un dossier non confiance. La base de confiance est `~/.vibe/trusted_folders.toml`.

- Interactif : Vibe demande à la première ouverture d'un dossier inconnu (la cible est l'ancêtre le plus proche contenant un `.git`).
- Programmatique (`vibe -p`) : jamais de prompt, le dossier est non confiance → utiliser `--trust` pour la session.
- Gérer : `/trusted-folders` dans la session, ou `vibe --trust` ponctuel.

## 3. AGENTS.md — instructions par répertoire

Vibe charge `~/.vibe/AGENTS.md` plus tous les `AGENTS.md` depuis la racine du projet jusqu'au fichier lu. Un `AGENTS.md` dans un sous-dossier est injecté quand on lit un fichier en dessous. C'est le moyen standard de donner des règles au modèle par zone du code.

## 4. Policies d'approbation et agents

Chaque session = **1 agent** (ce que fait l'agent : instructions, modèle, outils) + **1 policy d'approbation** (quelles exécutions passent sans demander).

Policies : `ask` (tout demander), `accept-edits` (défaut : éditions auto-approuvées, le reste demandé), `smart-approve` (classifieur auto + "allow for remainder of session"), `auto-approve` (tout auto — à éviter au quotidien).

```toml
default_agent = "default"                  # ou un agent custom de ~/.vibe/agents/
default_approval_policy = "accept-edits"   # ask | accept-edits | smart-approve | auto-approve
enable_auto_approve = false                # interdit totalement le mode yolo (utile en entreprise)
```

Astuce : `Shift+Tab` cycler les policies dans la session ; `vibe --approval-policy ask -p "..."` en CLI.

## 5. Outils : permissions, allowlists, travail hors dossier

```toml
outside_workdir = "ask"        # "ask" (défaut) ou "deny" : accès fichiers/shell hors du dossier de travail

[tools.bash]
allowlist_extra = ["npm test", "uv run", "git status"]   # commandes toujours approuvées ("Always allow" y écrit)

[tools.read_file]
permission = "ask"             # ask | always | never
```

- `enabled_tools` / `disabled_tools` : filtrer les outils (glob `bash*`, regex `re:...`).
- Les chemins hors dossier demandent toujours une approbation explicite, même avec une allowlist ; `outside_workdir = "deny"` les refuse carrément.
- Les fichiers sensibles (`.env` et famille, `sensitive_file_patterns`) demandent une approbation même en lecture.
- `find` avec `-exec`/`-ok` demande toujours la permission, même allowlisté.

## 6. Hooks — automatiser le cycle de vie

Fichier `~/.vibe/hooks.toml` (et `.vibe/hooks.toml` par projet). Un hook = commande shell recevant un JSON sur stdin, répondant par code de sortie + JSON sur stdout.

Types d'événements : `pre_agent`, `pre_llm`, `post_llm`, `post_agent`, `pre_tool`, `post_tool`, `notification`, `session_start`, `session_end`.

```toml
[[hooks]]
name = "lint"
type = "post_agent"
command = "npm run lint --silent"
timeout = 60.0

[[hooks]]
name = "deny-rm-rf"
type = "pre_tool"
match = "re:bash|process_start"     # match aussi les processus en arrière-plan
strict = true                       # un échec bloque l'action (fail closed)
command = "python ~/.vibe/hooks/guard-bash.py"
```

Réponses structurées possibles : `decision: "allow"|"deny"` (+ `reason`), `hook_specific_output.prompt` (réécrire le prompt, `pre_agent`), `.tool_input` (réécrire les arguments, `pre_tool`), `.additional_context` (ajouter du contexte, `post_tool`/`pre_agent`/`session_start`). Voir [`config/hooks.toml.example`](../config/hooks.toml.example).

## 7. Agents personnalisés

Fichier TOML par agent dans `~/.vibe/agents/NOM.toml` (exemples dans [`examples/agents/`](../examples/agents/)) :

```toml
display_name = "Reviewer"
description = "Revue de code défensive"
instructions = """
Tu relis le code proposé et tu cherches : bugs, régressions, sécurité, lisibilité.
"""
active_model = "mistral-medium-3.5"   # alias d'un [[models]]
```

Un agent peut définir modèle, outils (`enabled_tools`/`disabled_tools`), skills, et des permissions d'outils **restrictives uniquement** (`ask`/`never`). Sélection : `vibe --agent reviewer`, `/agent reviewer`, `default_agent`.

Les **sous-agents** (`agent_type = "subagent"`) sont invoqués par le modèle lui-même (ex. `explore`, en lecture seule) pour déléguer.

## 8. Skills — savoir-faire chargeables à la demande

Une skill = dossier avec `SKILL.md` (frontmatter YAML) dans `~/.vibe/skills/<nom>/SKILL.md` :

```markdown
---
name: ma-skill
description: Ce que fait la skill et quand l'utiliser.
user-invocable: true
allowed-tools: bash read
---

# Instructions détaillées pour le modèle…
```

- Le modèle la charge via l'outil `skill` ; l'utilisateur tape `/ma-skill` si `user-invocable: true`.
- `user-invocable: false` = réservée au modèle ; `disable-model-invocation: true` = inverse.
- Gestion : `/skills` (lister, activer/désactiver, éditer). Filtrer : `enabled_skills` / `disabled_skills` en config.
- Exemple complet : [`examples/skills/`](../examples/skills/).

## 9. Prompts personnalisés

Fichier `.md` dans `~/.vibe/prompts/` (ou `.vibe/prompts/` projet), invoqué par `/nom-du-fichier`.

## 10. Sessions, logs, rétention

```toml
[session_logging]
enabled = true
save_dir = ""                 # défaut ~/.vibe/logs/session
generate_titles = true        # titres auto générés par un petit modèle
```

- `vibe -c` / `--continue` : reprend la dernière session **du dossier courant**.
- `vibe --resume <ID>` : reprend une session précise, quel que soit son dossier.
- `/sessions` (ou `←` sur un prompt vide) : page des sessions, recherche, fork, archivage.
- `/log` : chemin du log de la session ; `/log-level set DEBUG` pour tracer.

## 11. Comportement avancé utile

```toml
api_timeout = 720.0                  # timeout requête API (s)
api_retry_max_elapsed_time = 300.0   # budget de retry (s)
api_stream_idle_timeout = 300.0      # silence compté comme stall (s)
compaction_reasoning_limit_tokens = 32000
output_limit_retries = 6             # retries quand la réponse est coupée
include_commit_signature = true      # ajoute le Co-Authored-By dans les commits
bypass_tool_permissions = false      # NE PAS mettre true au quotidien
keep_awake = false                   # empêche la veille pendant un tour
enable_telemetry = true
enable_update_checks = true
```

Compaction automatique : le seuil se dérive de la fenêtre de contexte du modèle ; on peut le surcharger par modèle (`auto_compact_threshold` dans le `[[models]]`) ou globalement. `/compact` force une compaction manuelle, `/context` montre le remplissage de la fenêtre.
