# 07 — Audit de cybersécurité : skill `mistral-security-basics`

Audit réalisé le 2026-12-10 sur `~/.vibe/skills/mistral-security-basics/`.

## Source et chaîne d'approvisionnement

- Installée via `gh skill install jeremylongshore/claude-code-plugins-plus-skills plugins/saas-packs/mistral-pack/skills/mistral-security-basics/SKILL.md --agent mistral-vibe --scope user -f`
- Épinglée au tag `v4.34.0` / commit `ffbb192…` (métadonnées frontmatter), licence MIT, auteur nommé (Jeremy Longshore).
- skillsdirectory.com la note **grade A** (scan du 2026-09-03).

## Contenu du dossier

```
mistral-security-basics/
├── SKILL.md                    (82 lignes, frontmatter + consignes)
└── references/
    └── official-docs.md        (17 lignes, 5 liens)
```

Aucun script, aucun binaire, aucun fichier caché, aucun exécutable.

## Contrôles effectués

| Contrôle | Résultat |
|---|---|
| Fichiers exécutables / cachés | ✅ aucun — 2 fichiers Markdown uniquement |
| URLs externes | ✅ uniquement `docs.mistral.ai` (5 liens first-party) + le dépôt GitHub source |
| Patterns dangereux (curl/wget/eval/base64/exfil/webhook/…) | ✅ aucune commande réseau ou système ; les seuls matchs sont le vocabulaire défensif du texte (« tester injection, exfiltration… ») |
| Injection de prompt (« ignore les instructions », détournement de rôle) | ✅ absent |
| Encodage/obfuscation | ✅ 100 % ASCII hormis des tirets cadratin (U+2014) — aucun homoglyphe |
| Exfiltration de secrets | ✅ le skill exige l'inverse : « Exclure les secrets et données clients du output » |
| Portée des outils (`allowed-tools: Read,Glob,Grep,Write,Edit`) | ✅ cohérent avec une skill d'audit ; Write/Edit bornés par la policy d'approbation de Vibe |

## Verdict

**✅ Safe to use.** Contenu purement défensif (threat model, clés côté serveur,
least privilege, « le output du modèle n'accorde aucune autorité »), sans surface
d'attaque. Grade A confirmé.

## Points de vigilance ( mineurs )

1. **Collision de nom** : skillsdirectory référence une variante (rotation de clés,
   dépôt `Dicklesworthstone/pi_agent_rust`, dépôt qui ne la contient plus) ; la version
   installée est la variante « security boundary » de `claude-code-plugins-plus-skills`.
2. « Recheck these pages at execution time » peut amener le modèle à consulter
   `docs.mistral.ai` — domaine first-party, bénin, soumis à la policy d'approbation.
3. `allowed-tools` inclut Write/Edit : garder une policy d'approbation stricte
   (`ask` / `accept-edits`) lors d'un audit de sécurité, jamais `auto-approve`.
4. Métadonnée `compatibility: Designed for Claude Code` — sans effet sous Vibe.

## Méthode reproductible pour auditer n'importe quel skill

```bash
S=~/.vibe/skills/<nom>
ls -laR "$S"                                              # arborescence, fichiers cachés
grep -rhoE 'https?://[^ )"]+' "$S" | sort -u              # toutes les URLs
grep -rniE 'curl|wget|eval|base64|exfil|webhook|rm -rf' "$S"   # patterns suspects
python3 -c "import pathlib; [print(f, 'ASCII' if all(b<128 for b in f.read_bytes()) else 'NON-ASCII') for f in pathlib.Path('$S').rglob('*') if f.is_file()]"
gh skill preview OWNER/REPO <skill>                       # contenu avant install
```
