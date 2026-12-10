# Prompt personnalisé — copier dans ~/.vibe/prompts/review-pr.md
# Utilisation : /review-pr dans une session Vibe

Revue de pull request défensive. Procède ainsi :

1. Liste les fichiers modifiés et résume l'intention du changement en 2 phrases.
2. Pour chaque modification, cherche :
   - les régressions possibles (cas limites, valeurs nulles, ordre d'exécution),
   - les problèmes de sécurité (injection, secrets en dur, droits trop larges),
   - la lisibilité (noms, commentaires qui mentent, code mort).
3. Propose les tests qui manqueraient.
4. Termine par un verdict : "merge" / "demander des changements" + la liste courte des points bloquants.

Style : direct, sans jargon, chaque point sur une ligne avec fichier:ligne.
