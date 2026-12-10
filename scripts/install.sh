#!/usr/bin/env bash
# =============================================================================
# install.sh — Installe la base de configuration Vibe depuis ce dépôt.
# Usage :
#   ./scripts/install.sh            # installation guidée avec sauvegardes
#   ./scripts/install.sh --dry-run  # affiche les actions sans rien toucher
#   ./scripts/install.sh --force    # écrase sans demander (sauvegarde quand même)
#
# Ne touche JAMAIS à ~/.vibe/.env : la clé API se renseigne à la main.
# =============================================================================
set -euo pipefail

DRY_RUN=0
FORCE=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --force)   FORCE=1 ;;
    *) echo "Option inconnue : $arg" >&2; exit 2 ;;
  esac
done

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VIBE_HOME_DIR="${VIBE_HOME:-$HOME/.vibe}"

run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

backup() { # sauvegarde un fichier existant avant écrasement
  local f="$1"
  if [ -f "$f" ] && [ ! -f "$f.bak" ]; then
    run cp "$f" "$f.bak"
    echo "Sauvegarde : $f.bak"
  fi
}

install_file() { # install_file <source> <destination>
  local src="$1" dst="$2"
  if [ -f "$dst" ] && [ "$FORCE" -eq 0 ]; then
    backup "$dst"
    read -r -p "Écraser $dst ? [y/N] " answer
    case "$answer" in y|Y|yes|Yes) ;; *) echo "Ignoré : $dst"; return 0 ;; esac
  fi
  backup "$dst"
  run cp "$src" "$dst"
  echo "Installé : $dst"
}

echo "== pimp_mycat — installation de la config Vibe =="
echo "VIBE_HOME : $VIBE_HOME_DIR"
[ "$DRY_RUN" -eq 1 ] && echo "(mode dry-run : aucune modification)"

run mkdir -p "$VIBE_HOME_DIR"/{agents,prompts,skills,plugins,hooks}

# 1. Configuration principale (depuis le .example)
install_file "$REPO_DIR/config/config.toml.example" "$VIBE_HOME_DIR/config.toml"

# 2. Hooks (global)
install_file "$REPO_DIR/config/hooks.toml.example" "$VIBE_HOME_DIR/hooks.toml"

# 3. Exemples d'agents / prompts / skills
for f in "$REPO_DIR"/examples/agents/*.toml; do
  install_file "$f" "$VIBE_HOME_DIR/agents/$(basename "$f")"
done
for f in "$REPO_DIR"/examples/prompts/*.md; do
  install_file "$f" "$VIBE_HOME_DIR/prompts/$(basename "$f")"
done
for d in "$REPO_DIR"/examples/skills/*/; do
  name="$(basename "$d")"
  run mkdir -p "$VIBE_HOME_DIR/skills/$name"
  install_file "$d/SKILL.md" "$VIBE_HOME_DIR/skills/$name/SKILL.md"
done

# 3b. Script du hook de garde-fou référencé par hooks.toml
run mkdir -p "$VIBE_HOME_DIR/hooks"
install_file "$REPO_DIR/examples/hooks/guard-dangerous.py" "$VIBE_HOME_DIR/hooks/guard-dangerous.py"
run chmod +x "$VIBE_HOME_DIR/hooks/guard-dangerous.py"

# 4. Authentification : JAMAIS de .env copié automatiquement.
#    - Abonnement Le Chat (recommandé) : aucune clé, lancer `vibe --setup` (sign-in navigateur).
#    - Compte développeur : éditer À LA MAIN ~/.vibe/.env avec MISTRAL_API_KEY=...
if [ ! -f "$VIBE_HOME_DIR/.env" ]; then
  echo
  echo "== Authentification Mistral =="
  echo "Abonnement : lance simplement 'vibe --setup' (sign-in navigateur, aucune clé)."
  echo "Clé API     : édite À LA MAIN $VIBE_HOME_DIR/.env avec MISTRAL_API_KEY=ta-cle"
  echo "(modèle : $REPO_DIR/config/env.example — ne contient aucune vraie clé)"
fi

echo
echo "== Terminé =="
echo "Vérifie ensuite :  vibe --version && vibe -p \"Dis bonjour.\""
echo "Puis dans Vibe :   /reload   /config   /skills   /hooks"
