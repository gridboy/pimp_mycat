# 10 — Audit SEO / GEO / AEO complet : academie-nr.org

**Date** : 2026-12-10 · **Type** : audit complet · **Pages analysées** : 41 pages locales (toutes les pages servies : accueil, `pages/`, `pages/ressources/`, 12 pages d'entrée MOOC × 3 langues) + sitemap (35 URL) + robots.txt + vérifications live (accueil, veille, MOOC NR, llms.txt, mentions légales).

## Scores

| Dimension | Score | Statut |
|---|---|---|
| SEO | **9/10** | Fort |
| GEO | **9/10** | Fort |
| AEO | **9/10** ✅ | Fort |

> **AEO porté à 9/10 le 2026-12-10** (branche `fix/security-hardening-2026-12`, 2 commits) :
> 1. `HowTo` (6 étapes) + `FAQPage` (2 questions) sur les 3 pages certification FR/EN/NL ;
> 2. **tableau comparatif des 4 MOOCs** sur l'accueil (`<table class="mooc-compare">` + CSS,
>    éligible aux extraits « tableau ») ;
> 3. **section FAQ visible (3 Q/R factuelles) + schéma `FAQPage` nommé** sur les 10 pages MOOC
>    réelles (sensibilisation/NR/IA × FR/EN/NL + conception FR).
> Schémas extraits du contenu visible (validité garantie), 27 blocs JSON-LD valides au total
> (14 FAQPage, 3 HowTo). Tests : 47 node + 6 python OK, 4 `--check` OK — **aucune régression**.

## ✅ Ce qui marche très bien

- **Base technique propre** : title unique et bien dimensionné sur toutes les pages indexables, meta description présente, canonical partout, **1 seul H1** par page, OG 5/5 partout où c'est pertinent.
- **Schema JSON-LD riche et valide** : `Organization`, `WebSite`, `FAQPage` (accueil), `Course` × 9 pages MOOC, `WebPage`/`ContactPage`/`AboutPage`/`CollectionPage`/`ItemList`.
- **Internationalisation exemplaire** : hreflang fr/en/nl + `x-default` sur 33/41 pages (les 8 sans sont les pages `noindex` — correct), sitemap XML avec alternates xhtml.
- **robots.txt pensé GEO** : les robots IA (OAI-SearchBot, Claude-SearchBot, PerplexityBot, Google-Extended) sont **autorisés**, les bundles MOOC (artefacts Rise) exclus tout en gardant les pages d'entrée crawlables.
- **GEO natif** : `llms.txt` + `llms-full.txt` publiés (4,5 Ko / 64 Ko) — excellent signal pour les moteurs génératifs.
- **Pages non publiques correctement exclues** : mentions légales, cookies, monitoring en `noindex` (monitoring aussi `nofollow`).
- **Contenu moyen ~511 mots/page**, 25 titres formulés en questions (signal AEO naturel).
- Vérifié en production : titres/descriptions bien servis (accueil, veille, MOOC, llms.txt OK).

## ⚠️ Points à améliorer (par priorité)

1. **AEO — étendre le schéma FAQ** : `FAQPage` uniquement sur l'accueil. Les pages MOOC et ressources comportent des questions fréquentes potentielles → ajouter du FAQ/HowTo là où il y a de vraies Q/R (sans inventer de contenu).
2. **AEO — HowTo / Speakable** : aucun schéma `HowTo` ni `SpeakableSpecification`. Les pages « conception responsable » se prêtent à un HowTo.
3. **Contenu — pages d'entrée MOOC EN/NL courtes** (~155-160 mots) et page contact (~150 mots) : enrichir légèrement (objectifs, prérequis, durée, certificat) pour le SEO sémantique et les extraits IA.
4. **Divers — Twitter cards absentes sur les 6 pages légales/cookies** : impact nul (pages `noindex`), à faire uniquement par cohérence.
5. **Hors périmètre HTML** : Core Web Vitals / backlinks / autorité de domaine à mesurer avec PageSpeed Insights et un outil de netlinking — non évaluables depuis le HTML.

## Recommandations prioritaires

| Priorité | Action | Dimension | Effort | Impact |
|---|---|---|---|---|
| 🟡 Moyenne | Ajouter FAQPage/HowTo sur les pages MOOC et ressources | AEO | Moyen | Fort |
| 🟢 Rapide | Enrichir les landing MOOC EN/NL et contact (+80-120 mots utiles) | SEO/GEO | Faible | Moyen |
| 🟢 Rapide | Compléter les Twitter cards des pages légales (cohérence) | SEO | Faible | Faible |
| 🟡 Moyenne | Mesurer CWV (pagespeed.web.dev) et profil de backlinks | SEO | Externe | Fort |

## Méthodologie (reproductible)

```bash
# audit local complet (41 pages) : title, description, canonical, robots, OG/Twitter,
# JSON-LD, hreflang, H1, alt, nb mots — script node sans dépendances
node /tmp/seo-audit2.mjs
# vérifications live : accueil, robots.txt, sitemap.xml, pages clés, llms.txt
# robots.txt : autorise OAI-SearchBot, Claude-SearchBot, PerplexityBot, Google-Extended
```
