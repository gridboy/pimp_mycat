# 08 — Audit de cybersécurité du Mac (lecture seule, 2026-12-10)

Audit **read-only** : aucune modification, aucun secret affiché (valeurs comptées/hachées uniquement).

## ✅ Protections système — toutes actives

| Contrôle | État |
|---|---|
| macOS | 27.2.1 (build 26B131) |
| SIP (System Integrity Protection) | **enabled** |
| Gatekeeper | **assessments enabled** |
| FileVault (chiffrement disque) | **On** |
| Pare-feu applicatif | **enabled**, **stealth mode on** |
| Mises à jour auto | AutomaticCheckEnabled = 1 |
| Antivirus | Intego VirusBarrier actif (services chargés) |
| Kexts tiers | aucun chargé hors `com.apple` |

## ✅ Accès & comptes

- Un seul compte humain (`ggallon`), admin ; autres comptes = système (`daemon`, `nobody`, `root`).
- **sshd éteint** : port 22 non en écoute → pas de SSH entrant.
- Clés privées `~/.ssh/id_*` en `0600` ✅ ; `authorized_keys` en `0600` ✅.
- `~/.vibe/.env` **n'existe pas** (authentification par abonnement — cohérent).

## ⚠️ Points à corriger (mineurs)

1. **`~/.ssh/allowed_signers` en 644** (lisible par tous) → `chmod 600 ~/.ssh/allowed_signers`. Les `.pub` en 644 sont normaux.
2. **Pl edital racine dans `~/Library/LaunchAgents/`** : `com.lgsi.SwitchAppAgent.plist` appartient à `root`. Le dossier étant écrivable par l'utilisateur, un remplacement de ce fichier serait exécuté — à surveiller (origine : logiciel Logitech). Supprimer si Logitech Options est désinstallé.
3. **Services dev à l'écoute sur toutes les interfaces** (`*:port`) : `nginx *:8080`, `ControlCe *:5000` et `*:7000`, `rapportd *:53178`. Le pare-feu + stealth bloque les connexions entrantes non sollicitées, mais sur un réseau local non fiable ces ports répondent. Recommandation : n'écouter que sur `127.0.0.1` (comme postgres `127.0.0.1:5432` ✅ et les listeners Python locaux ✅).
4. LaunchAgents utilisateur actifs : GoogleUpdater/Keystone, homebrew nginx + postgresql@16, teams-caffeinate — tous légitimes, à réauditer si un nom inconnu apparaît.

## ✅ Hygiène des secrets dans le dépôt `pimp_mycat`

- Aucun fichier `.env`/`.pem`/`.key`/credential tracké ; `.gitignore` couvre `.env`, `*.bak`, `__pycache__/`.
- Historique git : les 4 valeurs distinctes après `MISTRAL_API_KEY=` sont des **placeholders** de doc (longueurs 3/6/18/28) — aucune vraie clé (les clés Mistral font ~32 caractères).
- 0 clé privée SSH, 0 clé AWS (`AKIA…`), 0 token GitHub (`ghp_…`) dans tout l'historique.

## ✅ Réseau

- DNS : 1.1.1.1 / 1.0.0.1 / 9.9.9.9 (Cloudflare) + résolveur local 10.0.0.243.
- Ports en écoute : voir §⚠️ (services dev) ; le reste est en loopback uniquement.

## Verdict global

**Bon niveau de sécurité** : SIP + Gatekeeper + FileVault + pare-feu stealth actifs, un seul admin, SSH off, pas de secrets exposés. 4 correctifs mineurs recommandés (permissions `allowed_signers`, plist root, bind loopback des services dev, réaudit périodique des LaunchAgents).

## Commandes de réaudit rapide (read-only)

```bash
csrutil status; spctl --status; fdesetup status
/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate
lsof -nP -iTCP -sTCP:LISTEN
ls -la ~/Library/LaunchAgents
stat -f '%Lp %N' ~/.ssh/allowed_signers ~/.vibe/.env 2>/dev/null
cd pimp_mycat && git log --all -p | grep -oE 'MISTRAL_API_KEY=[^ "]+' | awk -F= '{print length($2)}' | sort -n | uniq -c
```
