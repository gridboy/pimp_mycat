#!/usr/bin/env python3
"""Garde-fou pre_tool pour Vibe — copier dans ~/.vibe/hooks/guard-dangerous.py

Reçoit sur stdin le payload du hook pre_tool :
  {"hook_event_name": "pre_tool", "tool_name": "file_system.bash",
   "tool_input": {"command": "..."}, ...}

Répond sur stdout un JSON structuré ; exit 0.
  - commande dangereuse  -> {"decision": "deny", "reason": "..."}
  - sinon                -> exit 0, stdout vide (laisser passer)

Le hook correspondant (strict = true) bloque l'appel si ce script échoue.
"""
import json
import re
import sys

DANGEROUS = [
    (re.compile(r"\brm\s+(-[a-zA-Z]*r[a-zA-Z]*f|-[a-zA-Z]*f[a-zA-Z]*r)"), "rm récursif/force interdit"),
    (re.compile(r"\brm\s+-[a-zA-Z]*\s+(-[a-zA-Z]*\s+)*/(?:|\*|etc|usr|bin|var|home)\b"), "rm sur un répertoire système interdit"),
    (re.compile(r"\bmkfs\b|\bdd\s+.*of=/dev/"), "formatage de disque interdit"),
    (re.compile(r">\s*/dev/sd|\bshutdown\b|\breboot\b|\bhalt\b"), "commande système dangereuse"),
    (re.compile(r"\bchmod\s+-R\s+777\s+/\b|\bchown\s+-R\b"), "changement de droits massif interdit"),
    (re.compile(r"\bcurl\b[^|]*\|\s*(ba|z|sh)\b|\bwget\b[^|]*\|\s*(ba|z|sh)\b"), "pipe vers un shell interdit"),
]


def main() -> int:
    try:
        payload = json.load(sys.stdin)
    except json.JSONDecodeError:
        return 0  # fail-open : laisser Vibe gérer

    command = (payload.get("tool_input") or {}).get("command", "")
    if not command:
        return 0

    for pattern, reason in DANGEROUS:
        if pattern.search(command):
            print(json.dumps({"decision": "deny", "reason": reason}))
            return 0

    return 0  # stdout vide = laisser passer


if __name__ == "__main__":
    sys.exit(main())
