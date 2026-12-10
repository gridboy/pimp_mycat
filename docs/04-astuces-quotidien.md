# 04 — Astuces et trucs pour un usage quotidien efficace de Vibe

Toutes les commandes ci-dessous fonctionnent dans le Vibe CLI interactif. Objectif : aller vite, rester sûr, et garder la maîtrise.

## 1. Les 10 slash commands à connaître par cœur

| Commande | À quoi ça sert au quotidien |
|---|---|
| `/model` | Changer de modèle (`/` dans le picker = recherche floue ; `s` = session seule, `Entrée` = sauvegardé) |
| `/thinking high` | Changer le niveau de raisonnement sans ouvrir le picker |
| `/config` | Naviguer dans **tous** les réglages, voir leur valeur et leur couche d'origine (défaut / TOML / env) ; `Tab` change la cible de sauvegarde (user / projet / session) |
| `/reload` | Recharger config + skills + agents + hooks **sans redémarrer** |
| `/sessions` (ou `←` sur prompt vide) | Retrouver, renommer, forker, archiver, chercher dans toutes ses sessions |
| `/compact` | Compacter le contexte maintenant (résume la conversation) |
| `/context` | Voir ce qui remplit la fenêtre de contexte, par catégorie, + le seuil de compaction auto |
| `/goal <objectif>` | Donner un objectif durable que Vibe poursuit tour après tour (avec budget de tokens optionnel) |
| `/loop <planning> <prompt>` | Programmer une tâche récurrente (ex. `/loop weekdays at 9am review CI`) — max 50 loops, persiste entre sessions |
| `/hooks` `·` `/skills` `·` `/mcp` `·` `/plugins` | Gérer hooks, skills, serveurs MCP et plugins sans éditer de TOML à la main |

Autres utiles : `/rename <titre>`, `/retry [instructions]`, `/rewind` (revenir à un message précédent), `/branch` (fork de la conversation), `/pr` (PR/MR de la session et leur CI), `/whoami`, `/status`, `/copy`, `/raw`, `/cd <chemin>`, `/log`, `/log-level`, `/agent <nom>`, `/trusted-folders`, `/exit`.

## 2. Raccourcis clavier indispensables

| Raccourci | Action |
|---|---|
| `Entrée` / `Shift+Entrée` (ou `Ctrl+J`) | Envoyer / insérer un saut de ligne |
| `Esc` (ou `Ctrl+C`) | Interrompre le tour en cours — si rien n'a encore répondu, le prompt revient éditable |
| `Esc` ×2 sur prompt vide | Ouvrir le rewind (revenir en arrière dans la conversation) |
| `Ctrl+C` / `Ctrl+D` ×2 (~1 s) | Quitter (le 1er `Ctrl+C` interrompt ou vide l'input) |
| `Shift+Tab` | Changer de policy d'approbation (ask → accept-edits → smart-approve → auto-approve) |
| `↑` / `↓` | Historique des prompts (100 derniers, dans `~/.vibe/vibehistory`) |
| `Ctrl+R` | Recherche inversée dans l'historique (`Ctrl+S` = stash du brouillon) |
| `Ctrl+X` | Mode navigation au clavier dans la transcription (copier, déplier, ouvrir modèle/mode/contexte) |
| `Ctrl+O` | Tout déplier/replier d'un coup |
| `Shift+↑/↓` | Scroller la transcription |
| `Tab` | Autocomplétion des `/commandes`, `@fichiers` et `@plugins` |
| `Ctrl+G` | Ouvrir le brouillon dans `$EDITOR` |
| `Ctrl+V` | Coller une image du presse-papiers (pièce jointe vision) |
| `Ctrl+T` | Démarrer/arrêter l'enregistrement vocal (si mode voix activé) |

## 3. Les mentions `@` — donner du contexte sans copier-coller

- `@` seul liste les fichiers du dossier ; taper un chemin filtre. `Entrée` insère le chemin.
- `@fichier.txt` → le fichier est **re-lu à chaque tour** (résultat frais, pas de cache).
- `@dossier/` → le chemin reste dans le message, Vibe lit à la demande.
- `@image.png` → pièce jointe image pour les modèles vision (`supports_images = true`), max 8 images / 7,5 Mo.
- Glisser-déposer un chemin depuis le Finder colle automatiquement `@chemin`.
- `@plugin` (chip coloré) oriente l'agent vers les skills/outils de ce plugin pour la requête.

## 4. Sessions : reprendre là où on s'était arrêté

```bash
vibe -c                  # dernière session de CE dossier
vibe --resume <ID>       # une session précise, n'importe quel dossier
vibe -p "résume la doc"  # one-shot programmatique (jamais de prompt d'approbation :
                         # les appels non approuvés sont refusés, sauf --auto-approve)
vibe --worktree          # branche vibe/<slug> isolée sous $VIBE_HOME/worktrees
vibe --add-dir ../lib    # ajouter un dossier au contexte (répétable, confiance implicite)
```

- La session épingle le modèle, l'agent et la policy choisis au premier message : reprendre une session les conserve.
- `/clear` démarre une conversation vierge (qui suivra la config courante).

## 5. Sécurité au quotidien — ne pas désactiver les garde-fous

- Garder `outside_workdir = "ask"` (ou `"deny"`) : les accès hors dossier restent visibles.
- Ne pas activer `bypass_tool_permissions = true` ni `auto-approve` en permanence. Pour un one-shot ponctuel : `vibe -p "..." --auto-approve`.
- Allowlister plutôt qu'approuver au cas par cas : `[tools.bash] allowlist_extra = ["npm test"]` — le clic "Always allow" y écrit directement.
- `enable_auto_approve = false` pour interdire le mode yolo (utile en équipe/entreprise).
- Ne jamais ouvrir `.env` avec un outil : l'éditer à la main uniquement.

## 6. Gestion du contexte et des coûts

- `/context` : voir la répartition (prompt système, outils, skills, conversation) et la marge avant compaction auto.
- `/compact` : compacter manuellement quand la conversation enfle.
- `vibe -p "..." --max-turns 5 --max-tokens 100000 --max-price 2.0` : borner un run programmatique.
- Modèles chers = thinking réglé explicitement (`/thinking off` sur une tâche simple).

## 7. Par projet : un `.vibe/` de confiance

Dans chaque dépôt utile, créer `.vibe/` avec :

```
.vibe/
  config.toml      # surcharges projet (ex. modèle plus faible pour ce dépôt)
  AGENTS.md        # règles du projet (lu automatiquement à la racine)
  skills/          # skills spécifiques au projet
  hooks.toml       # ex. lint en post_agent
  prompts/         # prompts de routine du projet
```

Le dossier doit être **de confiance** (prompt au premier lancement, ou `/trusted-folders`). En CI / `vibe -p` : `vibe --trust -p "..."`.

## 8. Quand ça coince

- Warnings au démarrage (clé inconnue, outil mal réglé, MCP en échec) : boîte **Warnings** en haut de conversation ; `vibe -p` les imprime sur stderr. `VIBE_STRICT_CONFIG=1` pour transformer ça en erreur bloquante.
- `/log` + `/log-level set DEBUG` pour tracer un comportement.
- `/retry` après une erreur backend ou une interruption.
- `/release-notes` (alias `/whatsnew`) pour lire les nouveautés depuis la dernière version vue.
- `vibe config schema` pour valider un `config.toml` dans son éditeur.
