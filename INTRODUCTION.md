# Introduction — Configurer son Mistral et Vibe pas à pas

Ce dépôt est une **base complète et commentée** pour :

1. **bien configurer son Mistral dans Vibe** (clé API, provider, modèles, `config.toml`) ;
2. **installer green-vibe**, le plugin Numérique Responsable indispensable ;
3. **installer des skills communautaires** prêts à l'emploi (caveman, deep-research, challenge-my-thinking, structured-extraction) ;
4. **rendre Vibe opérationnel au quotidien** grâce aux astuces du guide `docs/04`.

Toutes les commandes ci-dessous sont copiables-collables telles quelles.

---

## 1. Installer Vibe CLI

```bash
uv tool install --python 3.14 mistral-vibe
vibe --version          # vérifie l'installation
vibe update             # vérifie les mises à jour (jamais de mise à jour silencieuse)
```

## 2. Se connecter à Mistral (une seule fois)

**Avec un abonnement (Le Chat) — recommandé, aucune clé API nécessaire :**

```bash
vibe --setup
# → "Launch browser" → connexion sur console.mistral.ai
# les tokens OAuth vont dans le keyring système (VIBE_TOKEN_STORE=keyring|file|memory)
```

**Avec une clé API (compte développeur) — alternative :**

```bash
# Éditer À LA MAIN le fichier de secrets — jamais avec un outil :
$EDITOR ~/.vibe/.env        # contient : MISTRAL_API_KEY=ta-cle
```

Vérification (dans les deux cas) :

```bash
vibe -p "Dis bonjour en une phrase."
# en interactif : /whoami  → utilisateur, workspace, plan
```

> Règle d'or : `~/.vibe/.env` contient des secrets. On ne le lit, ne l'affiche,
> ne le copie et ne le commit **jamais**. Avec un abonnement, on n'a pas besoin
> de ce fichier.

## 3. Récupérer et installer cette base

```bash
git clone https://github.com/gridboy/pimp_mycat.git
cd pimp_mycat

./scripts/install.sh --dry-run    # voir ce qui sera fait, sans rien toucher
./scripts/install.sh              # installe config.toml, hooks, agents, skills d'exemple
```

Le script sauvegarde tout fichier existant en `.bak` et ne touche jamais `.env`.
Puis, dans Vibe : `/reload` pour recharger la configuration.

## 4. Installer green-vibe — le plugin Numérique Responsable

**Pourquoi c'est génial** : [green-vibe](https://github.com/Institut-du-Numerique-Responsable/green-vibe)
(Institut du Numérique Responsable) embarque **312 règles de sobriété numérique**
qui couvrent Green IT, IT for Green, IT for Social et Social for IT — écoconception,
accessibilité (RGAA), référentiels GR491/GRESB, hébergement, sobriété des requêtes IA,
éthique. Il inclut des **validateurs d'audit déterministes** et termine chaque
intervention par un **bilan pédagogique** fondé sur les règles réellement appliquées.
C'est le premier plugin à installer : il rend toutes les autres décisions de
configuration (modèles, tokens, hébergement) responsables. *(gridboy est
contributeur du projet — PR #1 : 286 règles, 25 catalogues, doc bilingue.)*

```bash
# Installation (scope utilisateur par défaut → ~/.vibe/plugins/green-vibe)
git clone https://github.com/Institut-du-Numerique-Responsable/green-vibe.git /tmp/green-vibe
cd /tmp/green-vibe && ./scripts/install.sh

# Activation dans Vibe :
#   /reload-plugins   puis   /plugins   pour vérifier
```

Prérequis : Mistral Vibe + `python3 >= 3.10` (bibliothèque standard uniquement).

## 5. Installer les skills communautaires

```bash
cd pimp_mycat
./scripts/install-skills.sh        # installe les 4 skills ci-dessous en une fois
```

Ou individuellement (nécessite `gh >= 2.90`, commande `gh skill`) :

```bash
gh skill install Shawnchee/caveman-skill caveman \
  --agent mistral-vibe --scope user -f

gh skill install claude-office-skills/skills deep-research \
  --agent mistral-vibe --scope user -f

gh skill install gdellis/Agent-Skills analysis/challenge-my-thinking \
  --agent mistral-vibe --scope user -f

gh skill install bionic-gpt/bionic-gpt structured-extraction \
  --agent mistral-vibe --scope user -f
```

Vérification dans Vibe : `/skills` liste les skills installés ;
`gh skill list --agent mistral-vibe` côté shell.
Détail des apports de chaque skill : `docs/05-skills-communautaires.md`.

### 5b. Skills du registre agentskills.io (standard ouvert Agent Skills)

Le standard [agentskills.io](https://agentskills.io/home) se gère avec le CLI `skills`
(vercel-labs) qui installe directement pour Mistral Vibe (`-a mistral-vibe -g`) :

```bash
./scripts/agentskill.sh    # installe 6 skills recommandés, voir docs/06
```

Soit, une commande par skill :

```bash
npx -y skills add bytedance/deer-flow            --skill frontend-design              -g -a mistral-vibe -y
npx -y skills add bytedance/deer-flow            --skill deep-research                -g -a mistral-vibe -y
npx -y skills add github/awesome-copilot         --skill excalidraw-diagram-generator -g -a mistral-vibe -y
npx -y skills add github/awesome-copilot         --skill sql-optimization             -g -a mistral-vibe -y
npx -y skills add github/awesome-copilot         --skill refactor                     -g -a mistral-vibe -y
npx -y skills add davila7/claude-code-templates  --skill seo-audit --full-depth      -g -a mistral-vibe -y
npx -y skills add davila7/claude-code-templates  --skill prompt-library --full-depth -g -a mistral-vibe -y
npx -y skills add davila7/claude-code-templates  --skill bash-linux --full-depth     -g -a mistral-vibe -y

# mistral-security-basics (skillsdirectory.com, grade A) — via gh skill, chemin exact :
gh skill install jeremylongshore/claude-code-plugins-plus-skills \
  plugins/saas-packs/mistral-pack/skills/mistral-security-basics/SKILL.md \
  --agent mistral-vibe --scope user -f
```

Explorer d'autres skills (Code Review, Testing, DevOps, SEO…) :
`npx skills find "code review"`. Détails : `docs/06-agentskills-io.md`.

## 6. Vérifier que tout fonctionne

```bash
vibe -p "Résume ce dépôt en 3 points."
# puis en interactif :
vibe
#   /skills     → voir caveman, deep-research, challenge-my-thinking, structured-extraction
#   /plugins    → voir green-vibe
#   /config     → ajuster modèle, thème, outils…
```

## 7. Ensuite

- Guide détaillé de la configuration Mistral : `docs/02-configurer-mistral.md`
- Configuration avancée (hooks, agents, confiance) : `docs/03-configuration-avancee.md`
- Astuces quotidiennes (slash commands, raccourcis, sessions) : `docs/04-astuces-quotidien.md`
