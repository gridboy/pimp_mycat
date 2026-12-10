---
name: exemple-skill
description: Exemple de skill Vibe — montre le format SKILL.md et quand l'utiliser (à remplacer par ta propre skill).
user-invocable: true
allowed-tools: bash read
---

# Exemple de skill

Ce fichier est un modèle. Une skill = dossier `~/.vibe/skills/<nom>/SKILL.md` avec ce
frontmatter YAML, puis les instructions pour le modèle en Markdown.

- `user-invocable: true` → l'utilisateur peut taper `/exemple-skill`.
- `user-invocable: false` → seul le modèle peut la charger (outil `skill`).
- `disable-model-invocation: true` → visible pour l'utilisateur, invisible pour le modèle.
- `allowed-tools` restreint les outils disponibles pendant la skill.

## Corps de la skill

Décris ici précisément la procédure, les commandes à lancer, le format de sortie attendu,
les pièges connus. Plus c'est concret, plus le modèle l'appliquera fidèlement.
