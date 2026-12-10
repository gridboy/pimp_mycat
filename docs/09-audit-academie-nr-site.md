# 09 — Audit de cybersécurité : `academie-nr-site` (INR)

Périmètre : `/Volumes/Ugreen/projects/inr/academie-nr-site` (site statique HTML/JS, déploiement SFTP via GitHub Actions). Audit read-only, 2026-12-10. Aucun secret affiché (patterns comptés uniquement).

## ✅ Points forts

| Domaine | Constat |
|---|---|
| Secrets | 0 secret dans les fichiers trackés et dans tout l'historique git (0 `AKIA…`, 0 `ghp_…`, 0 clé privée, 0 JWT) ; `.gitignore` couvre `token.txt`, `*.token`, `.remember/`, `ops/`, `*.log` |
| En-têtes HTTP | HSTS `includeSubDomains`, `X-Frame-Options: SAMEORIGIN`, `nosniff`, `Referrer-Policy`, `Permissions-Policy` (caméra/mic/geo off), COOP, CORP |
| CSP | **double CSP bien pensée** : stricte (sans `eval`) pour le site ; `unsafe-eval`/`blob:`/`https:` images autorisées **uniquement** sous `/mooc-*/<lang>/<dossier>/` (exports Rise/Storyline) — bien documentée dans `.htaccess` |
| PHP | exécution bloquée (`FilesMatch` deny sur php/phtml/cgi/pl/py/sh + `deployment-version.json`), `Options -Indexes`, stubs `index.php` « Access Forbidden » |
| Déploiement | secrets SFTP via GitHub Secrets (jamais en dur), `permissions: contents: read`, pas de `pull_request_target`, verrou de concurrence, contrôle anti-rollback, tests exécutés avant transfert ; déploiement **incrémental** (seuls les fichiers modifiés sont envoyés) |
| Veille (flux externe) | `render-veille.mjs` **échappe** toutes les valeurs du flux (titre, URL, extrait, tags) → pas de XSS ; `veille.js` utilise `textContent` |
| Matomo | suivi cookieless, DNT respecté, URL nettoyée (pas de query/fragment), aucun token côté client |
| Consentement | tarteaucitron **auto-hébergé** (pas de CDN externe), conforme CSP |
| security.txt | présent (`.well-known/security.txt`, contact + expiration 2027) |
| Historique | l'ancien `AUDIT-2026-09-08.md` montre des correctifs réels (FTP non chiffré → SFTP, CSP Matomo) |

## ⚠️ Points à corriger (par priorité)

1. **Moyen — chaîne « flux externe → commit → déploiement auto »** : `refresh-veille.yml` (cron) a `permissions: contents: write`, commit sur `main`, et `deploy.yml` déploie chaque push sur `main`. Le contenu du flux est échappé (pas de XSS), mais un flux compromis pourrait injecter du contenu (défiguration). Pistes : déployer uniquement sur `workflow_dispatch`, ou épingler/vérifier la source du flux.
2. **Faible — action GitHub épinglée par tag** : `appleboy/scp-action@v1.0.0` → épingler par SHA de commit (les tags sont mutables). SFTP par **mot de passe** → préférer une clé SSH.
3. **Faible — aucun refus des dotfiles dans `.htaccess`** : `.git/`, `.remember/`, `.github/`, `.claude/` ne sont pas servis aujourd'hui (déploiement incrémental de fichiers trackés uniquement, et ces dossiers ne le sont pas), mais ajouter une règle défensive : `RedirectMatch 404 /\.` ou un `FilesMatch "^\."` → `Require all denied`.
4. **Faible — bibliothèque vendored en retard** : tarteaucitron embarqué en **1.37.0**, dernière version npm **1.39.0** → mettre à jour (vérifier le changelog).
5. **Info — CSP encore en `'unsafe-inline'`** pour les scripts (config `SITE_CONFIG` en ligne) → étudier nonces/hachages.
6. **Info — `.remember/`** (notes internes) est en `0700` sur disque ✅ mais dans la racine web.

## Verdict

**Bon niveau global, aucune fuite de secrets, déploiement propre.** Aucun point critique ; 1 point moyen (chaîne cron→deploy) et 3 faibles à planifier.

## ✅ Correctifs appliqués (branche `fix/security-hardening-2026-12`, 2026-12-10)

| Point | Correctif | Preuve de non-régression |
|---|---|---|
| Faible — dotfiles | `.htaccess` : `RedirectMatch 404 "^/\.(?!well-known(?:/|$))[^/]*(?:/|$)"` (défense en profondeur ; le filtre `isPublicFile` du déploiement bloque déjà les dotfiles, testé) | regex validée sur 16 cas (bloque `/.git/config`, `/.env`, `/.remember/…` ; laisse `/.well-known/security.txt`, ACME et tout le site) |
| Faible — tag mutable | `deploy.yml` : `appleboy/scp-action@ff85246acaad7bdce478db94a363cd2bf7c90345 # v1.0.0` | YAML valide (ruby Psych) ; test `seo-discovery.test.mjs` mis à jour pour **exiger** l'épingle SHA 40 hex |
| Faible — lib en retard | tarteaucitron **1.37.0 → 1.39.0** (inclut le correctif de sécurité v1.39.0 « be sure a service is loaded ») | suite complète rejouée |
| — | `.gitignore` : `__pycache__/` | — |

**Résultats des tests, avant = après** : 47 tests node pass / 0 fail, 6 tests python OK, et les 4 `--check` du workflow (`render-veille`, `generate-sitemap`, `render-chrome`, `generate-llms-full`) OK. **Aucune régression.**

**Reste ouvert (non modifié pour éviter tout changement de comportement)** : le point moyen « cron `refresh-veille.yml` → commit sur `main` → déploiement auto » — le contenu du flux est échappé (pas de XSS), mais si vous voulez, on peut déplacer le déploiement sur `workflow_dispatch` uniquement : à décider ensemble.

## Commandes de réaudit rapide (read-only)

```bash
cd /Volumes/Ugreen/projects/inr/academie-nr-site
git ls-files -z | xargs -0 grep -lIE 'AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{20,}|BEGIN [A-Z ]*PRIVATE KEY' 2>/dev/null   # secrets trackés
git log --all -p | grep -cE 'AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{20,}'                                                   # historique
npm view tarteaucitronjs version                                                                                      # retard lib vendored
grep -nE 'permissions:|pull_request_target|secrets\.' .github/workflows/*.yml                                         # workflows
```
