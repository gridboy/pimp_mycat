# 02 — Configurer Mistral (providers, modèles, environnement)

Ce guide explique comment brancher Vibe sur l'API Mistral et choisir ses modèles. La référence : `~/.vibe/config.toml` (format TOML) + `~/.vibe/.env` (clés) + variables d'environnement préfixées `VIBE_`.

## 1. Le provider Mistral (déjà prêt par défaut)

Le provider `mistral` est embarqué. Deux modes d'authentification :

- **Abonnement (Le Chat)** : sign-in navigateur via `vibe --setup` — aucune clé
  nécessaire ; les tokens OAuth vivent dans le keyring système (`VIBE_TOKEN_STORE`).
- **Clé API** : variable `MISTRAL_API_KEY` définie via `~/.vibe/.env` ou l'environnement.

Dans les deux cas, le catalogue de modèles Mistral est disponible (`enable_model_catalog = true`) et `/whoami` confirme la connexion.

```toml
[[providers]]
name = "mistral"
api_base = "https://api.mistral.ai/v1"
api_key_env_var = "MISTRAL_API_KEY"
backend = "mistral"
```

Les variantes régionales existent (`api.eu.mistral.ai`, `api.us.mistral.ai`) : changer `api_base` suffit, la clé reste la même.

## 2. Choisir son modèle actif

```toml
active_model = "mistral-medium-3.5"   # alias du modèle actif
```

- Mettre `""` (ou retirer la ligne) pour suivre le modèle recommandé par le catalogue.
- Surcharger ponctuellement : `VIBE_ACTIVE_MODEL=mon-alias vibe ...` ou `vibe --model mon-alias` (non sauvegardé), ou `/model` dans la session.

## 3. Déclarer des modèles avec alias, prix et niveau de raisonnement

```toml
[[models]]
name = "mistral-vibe-cli-latest"        # nom canonique côté API
provider = "mistral"
alias = "mistral-medium-3.5"             # nom court utilisé par /model et --model
temperature = 1.0
input_price = 1.5                        # $ par million de tokens en entrée
output_price = 7.5
cached_input_price = 0.15                # tarif du cache (optionnel)
thinking = "high"                        # off | low | medium | high | xhigh | max
supports_images = true                   # modèle vision (accepte les images @-mentionnées)
```

Niveaux de thinking : `off`, `low`, `medium`, `high`, `xhigh`, `max` (selon le modèle). On peut aussi définir la liste offerte par `/thinking` :

```toml
thinking_levels = ["off", "low", "medium", "high"]
```

## 4. Restreindre les modèles sélectionnables

```toml
allowed_models = ["mistral-vibe-cli-*"]  # glob ou "re:" regex, sur les noms canoniques API
```

Utile en entreprise pour n'autoriser que certains modèles du catalogue.

## 5. Modèles utilitaires (titre de session, smart-approve, suggestions)

```toml
[utility_models]
title = "active"             # "active" = modèle de la session, sinon alias d'un [[models]]
smart_approve = "active"
prompt_suggestion = "local"
```

Sans réglage, ces tâches utilisent un petit modèle rapide Mistral quand disponible, sinon le modèle de la session (plus coûteux).

## 6. Modèle de vision séparé (optionnel)

Si le modèle actif ne voit pas les images, désigner un modèle vision :

```toml
[vision_model]
name = "mistral-vibe-cli-latest"
provider = "mistral"
alias = "vision"
supports_images = true       # obligatoire
```

Par défaut, un modèle non-vision emprunte automatiquement un modèle `supports_images` du **même provider** ; `[vision_model]` sert à viser un autre provider.

## 7. Variables d'environnement utiles

| Variable | Rôle |
|---|---|
| `VIBE_HOME` | Déplace le home Vibe (défaut `~/.vibe`) |
| `MISTRAL_API_KEY` | Clé API du provider Mistral — **inutile avec un abonnement** (sign-in navigateur via `vibe --setup`) |
| `VIBE_ACTIVE_MODEL` | Surcharge le modèle actif |
| `VIBE_*` | **Toute** clé de config est surchargeable avec le préfixe `VIBE_` (ex. `VIBE_STRICT_CONFIG=1`) |
| `VIBE_TOKEN_STORE` | `keyring` \| `file` \| `memory` — stockage des tokens OAuth MCP |
| `VIBE_STRICT_CONFIG` | `1`/`true` : refuse une config avec une clé inconnue (sinon simple warning) |
| `LOG_LEVEL` | `DEBUG` à `CRITICAL` pour `~/.vibe/logs/vibe.log` |
| `VIBE_SESSION` | Vibe la passe à `1` dans l'environnement des commandes shell qu'il exécute |

Astuce : `vibe config schema` imprime le schéma JSON de **tous** les réglages — idéal pour valider son `config.toml` dans un éditeur.

## 8. Connecteurs Mistral (GitHub, Gmail, web search…)

Ils se découvrent automatiquement quand le provider actif est Mistral et la clé définie. Pilotage :

```toml
enable_connectors = true                       # interrupteur général

[[connectors]]
name = "github"
disabled = true                                # cache tous ses outils

[[connectors]]
name = "linear"
disabled_tools = ["delete_issue"]              # cache seulement certains outils
```

## 9. Serveurs MCP

Ajouter un serveur MCP depuis le shell (hors session) :

```bash
vibe mcp add mistralai \
  --url https://api.mistral.ai/mcp \
  --transport streamable-http \
  --api-key-env MISTRAL_API_KEY

vibe mcp add linear --url https://mcp.linear.app/mcp          # OAuth (login navigateur)
vibe mcp remove mistralai
```

Ou en TOML : bloc `[[mcp_servers]]` avec `transport = "stdio"` (`command` + `args`) ou `"http"`/`"streamable-http"` (`url`), et `[mcp_servers.auth]` en `static` (clé API) ou `oauth` (scopes). Dans la session : `/mcp`, `/mcp add <url>`, `/mcp login <alias>`.

## 10. Valider sa configuration

- Démarrage : toute clé inconnue, réglage retiré ou outil mal configuré apparaît dans la boîte **Warnings** (et sur stderr avec `vibe -p`).
- `strict_config = true` (ou `VIBE_STRICT_CONFIG=1`) : au lieu d'un warning, Vibe refuse de démarrer avec la liste des problèmes.
- `/reload` recharge config, agents, skills et hooks **sans redémarrer**.
