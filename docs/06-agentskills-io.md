# 06 — Skills du registre agentskills.io (standard Agent Skills ouvert)

[agentskills.io](https://agentskills.io/home) est le site de référence du **standard ouvert
Agent Skills** : une skill = un dossier avec un `SKILL.md` (métadonnées `name` +
`description` + instructions), chargeable à la demande par tout agent compatible —
dont Mistral Vibe. Les skills s'y classent par catégories : **Frontend Design,
Code Review, Testing, DevOps, SEO Optimizer**, etc.

## Installation universelle : le CLI `skills`

Le standard se gère avec le CLI de Vercel Labs (`npx skills`), qui installe
directement dans le bon dossier de l'agent (`~/.vibe/skills/` pour
`-a mistral-vibe -g`) :

```bash
npx -y skills add <owner/repo> --skill <nom> -g -a mistral-vibe -y
```

## Installation rapide depuis ce dépôt

```bash
./scripts/agentskill.sh            # installe les 9 skills recommandés ci-dessous
./scripts/agentskill.sh --dry-run  # voir les commandes sans exécuter
./scripts/agentskill.sh seo-audit  # un seul skill
```

Explorer le registre : `npx skills find "code review"` ou `npx skills find seo`.

## Les 6 skills recommandés (correspondance handle agentskills.io → dépôt GitHub)

| Handle agentskills.io (`/learn @…`) | Commande d'installation | Apport |
|---|---|---|
| `@bytedance/frontend-design` | `npx skills add bytedance/deer-flow --skill frontend-design -g -a mistral-vibe -y` | UI production-grade : design distinctif, typographie, anti-"look IA générique" |
| `@bytedance/deep-research` | `npx skills add bytedance/deer-flow --skill deep-research -g -a mistral-vibe -y` | Enquêtes approfondies avec preuves sourcées et synthèse multi-dimensions |
| `@github/excalidraw-diagram-generator` | `npx skills add github/awesome-copilot --skill excalidraw-diagram-generator -g -a mistral-vibe -y` | Diagrammes `.excalidraw` (archi, flowcharts, mind maps) depuis du langage naturel |
| `@github/sql-optimization` | `npx skills add github/awesome-copilot --skill sql-optimization -g -a mistral-vibe -y` | Tuning SQL universel : plans d'exécution, index, pagination, N+1 (MySQL, PG, SQL Server, Oracle) |
| `@github/refactor` | `npx skills add github/awesome-copilot --skill refactor -g -a mistral-vibe -y` | Refactoring sûr d'un fichier/ dossier avec plan et revue |
| `@davila7/seo-audit` | `npx skills add davila7/claude-code-templates --skill seo-audit -g -a mistral-vibe -y --full-depth` | Audit SEO on-page/technique d'une URL, rapport structuré |
| `@davila7/prompt-library` | `npx skills add davila7/claude-code-templates --skill prompt-library -g -a mistral-vibe -y --full-depth` | Bibliothèque de prompts éprouvés : rôles, templates par tâche, techniques de raffinement de prompt |
| `@davila7/bash-linux` | `npx skills add davila7/claude-code-templates --skill bash-linux -g -a mistral-vibe -y --full-depth` | Patterns Bash/Linux : commandes critiques, piping, gestion d'erreurs, scripting |
| `mistral-security-basics` ([skillsdirectory.com](https://www.skillsdirectory.com/skills/dicklesworthstone-mistral-security-basics), grade A) | `gh skill install jeremylongshore/claude-code-plugins-plus-skills plugins/saas-packs/mistral-pack/skills/mistral-security-basics/SKILL.md --agent mistral-vibe --scope user -f` | Sécurité Mistral : threat model des credentials, .env/.gitignore, rotation de clés, least privilege, validation des entrées. *Note : le dépôt d'origine `Dicklesworthstone/pi_agent_rust` ne la contient plus ; la source vivante est `claude-code-plugins-plus-skills`.* |

Vérifications :

```bash
npx skills list -g -a mistral-vibe     # côté shell
# dans Vibe : /skills                    # côté interface
npx skills update -g                   # mettre à jour les skills globaux
```

## Notes

- `deep-research` existe dans deux sources (claude-office-skills via `gh skill`,
  bytedance/deer-flow via `npx skills`) : le nom de dossier étant identique dans
  `~/.vibe/skills/`, la dernière installation installée occupe le nom — garder une
  seule des deux sources selon le style de rapport souhaité.
- Le CLI `skills` peut symlinker ou copier (`--copy`) ; par défaut il copie dans le
  dossier de l'agent global.
- Sécurité : inspecter le `SKILL.md` d'un skill tiers avant installation dans un
  environnement sensible (`npx skills add <repo> -l` liste, puis lisez le contenu).
- Autres catégories à explorer sur agentskills.io : **Code Review** (`sql-code-review`,
  `postgresql-code-review` dans `github/awesome-copilot`), **Testing**, **DevOps** —
  recherchables via `npx skills find "testing"` / `npx skills find "ci cd"`.
