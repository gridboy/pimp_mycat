#!/usr/bin/env bash
# =============================================================================
# agentskill.sh — Installe les skills du registre agentskills.io (standard
# Agent Skills ouvert) pour Mistral Vibe, en scope global utilisateur.
#
# Prérequis : Node.js (npx) — le CLI utilisé est `skills` (vercel-labs/skills),
#   la commande d'installation universelle du standard Agent Skills :
#     npx skills add <owner/repo> --skill <nom> -g -a mistral-vibe -y
#
# Usage :
#   ./scripts/agentskill.sh            # installe les 6 skills recommandés
#   ./scripts/agentskill.sh --dry-run  # affiche les commandes sans exécuter
#   ./scripts/agentskill.sh <skill>    # n'installe qu'un skill de la liste
#
# Explorer d'autres skills :  npx skills find "code review"
#   ou https://agentskills.io/home  (catégories : Frontend Design, Code Review,
#   Testing, DevOps, SEO Optimizer…)
# =============================================================================
set -euo pipefail

DRY_RUN=0
ONLY=""
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    *) ONLY="$arg" ;;
  esac
done

if ! command -v npx >/dev/null 2>&1; then
  echo "Erreur : 'npx' (Node.js) est requis pour le CLI skills." >&2
  exit 1
fi

run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

# handle agentskills.io  →  repo GitHub + nom du skill
# - repo bytedance/deer-flow    : frontend-design, deep-research
# - repo github/awesome-copilot  : excalidraw-diagram-generator, sql-optimization, refactor
# - repo davila7/claude-code-templates : seo-audit (arborescence imbriquée)
install_skill() { # install_skill <repo> <skill> [extra-flags]
  local repo="$1" skill="$2"; shift 2
  if [ -n "$ONLY" ] && [ "$ONLY" != "$skill" ]; then return 0; fi
  echo "==> $repo @ $skill"
  run npx -y skills add "$repo" --skill "$skill" -g -a mistral-vibe -y "$@"
}

echo "== Installation des skills agentskills.io pour Mistral Vibe (global) =="
[ "$DRY_RUN" -eq 1 ] && echo "(mode dry-run)"

install_skill bytedance/deer-flow               frontend-design
install_skill bytedance/deer-flow               deep-research
install_skill github/awesome-copilot            excalidraw-diagram-generator
install_skill github/awesome-copilot            sql-optimization
install_skill github/awesome-copilot            refactor
install_skill davila7/claude-code-templates     seo-audit --full-depth
install_skill davila7/claude-code-templates     prompt-library --full-depth
install_skill davila7/claude-code-templates     bash-linux --full-depth

# mistral-security-basics (skillsdirectory.com/skills/dicklesworthstone-mistral-security-basics)
# Le dépôt d'origine Dicklesworthstone/pi_agent_rust ne la contient plus ; la source
# vivante est jeremylongshore/claude-code-plugins-plus-skills (chemin exact, install
# légère via gh skill plutôt qu'un clone complet du dépôt).
if [ -n "$ONLY" ] && [ "$ONLY" != "mistral-security-basics" ]; then :; else
  echo "==> jeremylongshore/claude-code-plugins-plus-skills @ mistral-security-basics"
  if command -v gh >/dev/null 2>&1; then
    run gh skill install jeremylongshore/claude-code-plugins-plus-skills \
      plugins/saas-packs/mistral-pack/skills/mistral-security-basics/SKILL.md \
      --agent mistral-vibe --scope user -f
  else
    echo "Erreur : 'gh' requis pour mistral-security-basics" >&2
    [ "$DRY_RUN" -eq 1 ] || exit 1
  fi
fi

echo
echo "== Vérification =="
if [ "$DRY_RUN" -eq 1 ]; then
  echo "[dry-run] npx skills list -g -a mistral-vibe"
else
  npx -y skills list -g -a mistral-vibe 2>/dev/null || true
fi
echo
echo "Dans Vibe : /skills pour les voir, /reload si besoin."
