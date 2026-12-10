#!/usr/bin/env bash
# =============================================================================
# install-skills.sh — Installe les skills communautaires recommandés pour
# Mistral Vibe, en scope utilisateur (~/.vibe/skills/, disponibles partout).
#
# Usage :
#   ./scripts/install-skills.sh            # installe les 4 skills
#   ./scripts/install-skills.sh --dry-run  # affiche les commandes sans exécuter
#
# Prérequis : gh CLI >= 2.90 avec la commande `gh skill` (preview).
# =============================================================================
set -euo pipefail

DRY_RUN=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    *) echo "Option inconnue : $arg" >&2; exit 2 ;;
  esac
done

if ! command -v gh >/dev/null 2>&1; then
  echo "Erreur : 'gh' (GitHub CLI) est requis. Installez-le : https://cli.github.com" >&2
  exit 1
fi

run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

SKILLS=(
  "Shawnchee/caveman-skill caveman"
  "claude-office-skills/skills deep-research"
  "gdellis/Agent-Skills analysis/challenge-my-thinking"
  "bionic-gpt/bionic-gpt structured-extraction"
)

echo "== Installation des skills communautaires pour Mistral Vibe (scope user) =="
[ "$DRY_RUN" -eq 1 ] && echo "(mode dry-run)"

for entry in "${SKILLS[@]}"; do
  # shellcheck disable=SC2086
  run gh skill install $entry --agent mistral-vibe --scope user -f
done

echo
echo "== Skills installés =="
if [ "$DRY_RUN" -eq 1 ]; then
  echo "[dry-run] gh skill list --agent mistral-vibe"
else
  gh skill list --agent mistral-vibe || true
fi
echo
echo "Dans Vibe : /skills pour les voir, /reload si besoin."
