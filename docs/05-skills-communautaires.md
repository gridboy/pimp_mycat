# 05 — Skills communautaires recommandés et leur installation

Quatre skills installés en **scope utilisateur** pour Mistral Vibe (`~/.vibe/skills/`),
donc disponibles dans tous les projets. Prérequis : `gh >= 2.90` (commande `gh skill`, preview).

## Installation rapide

```bash
./scripts/install-skills.sh
```

## Installation manuelle (une commande par skill)

```bash
# 1. Caveman — mode terser, économie de tokens
gh skill install Shawnchee/caveman-skill caveman \
  --agent mistral-vibe --scope user -f

# 2. Deep research — rapports de recherche sourcés
gh skill install claude-office-skills/skills deep-research \
  --agent mistral-vibe --scope user -f

# 3. Challenge my thinking — avocat du diable / stress test
gh skill install gdellis/Agent-Skills analysis/challenge-my-thinking \
  --agent mistral-vibe --scope user -f

# 4. Structured extraction — extraction de données structurées et sourcées
gh skill install bionic-gpt/bionic-gpt structured-extraction \
  --agent mistral-vibe --scope user -f
```

Vérifications :

```bash
gh skill list --agent mistral-vibe     # côté shell
# dans Vibe : /skills                    # côté interface
```

Mise à jour : `gh skill update --agent mistral-vibe`.

## Apports de chaque skill

| Skill | Source GitHub | Apport | Quand l'utiliser |
|---|---|---|---|
| **caveman** | [Shawnchee/caveman-skill](https://github.com/Shawnchee/caveman-skill) | Mode réponse ultra-compressé : supprime le remplissage et la narration, garde code et faits techniques exacts. ~75 % de tokens de sortie en moins. | `/caveman`, "soit bref", "moins de tokens", réponses terses |
| **deep-research** | [claude-office-skills/skills](https://github.com/claude-office-skills/skills) | Recherche approfondie sur un sujet : synthèse multi-angles, analyse structurée, rapport détaillé avec sources compilées. | `/deep-research`, revue de littérature, étude marché/entreprise |
| **challenge-my-thinking** | [gdellis/Agent-Skills](https://github.com/gdellis/Agent-Skills) (`analysis/challenge-my-thinking`) | Partenaire de pensée socratique : perce les angles morts d'un plan, stress-teste une proposition, liste les risques. | `/challenge-my-thinking`, "challenge this", "devil's advocate", "what am I missing" |
| **structured-extraction** | [bionic-gpt/bionic-gpt](https://github.com/bionic-gpt/bionic-gpt) (`crates/builtin-skills/skills/structured-extraction`) | Extrait des preuves structurées et **localisées à leur source** depuis des documents (factures, contrats, emails…) avec validation. | `/structured-extraction`, extraction de champs vers un schéma JSON fiable |

## Bonnes pratiques

- **Caveman + coût** : idéal pour faire baisser la facture de tokens des longues sessions
  (complémentaire de `/thinking off` sur les tâches simples).
- **deep-research + `/goal`** : combiner avec un objectif durable pour un travail de
  recherche itératif qui progresse tour après tour.
- **challenge-my-thinking** : à invoquer **avant** de valider une décision d'architecture
  ou un plan de migration — pas en boucle.
- **structured-extraction** : penser à fournir le schéma JSON attendu dans le prompt.

## Alternative sans `gh skill`

Si `gh skill` n'est pas disponible, copier manuellement le dossier du skill :

```bash
mkdir -p ~/.vibe/skills
# exemple avec caveman :
git clone --depth 1 https://github.com/Shawnchee/caveman-skill.git /tmp/caveman-skill
cp -r /tmp/caveman-skill ~/.vibe/skills/caveman   # le dossier doit contenir SKILL.md
# puis /reload dans Vibe
```

Règle de sécurité : toujours inspecter le `SKILL.md` (et les scripts joints) d'un skill
tiers avant de l'installer dans un environnement contenant des secrets — `gh skill preview OWNER/REPO skill` affiche le contenu.
