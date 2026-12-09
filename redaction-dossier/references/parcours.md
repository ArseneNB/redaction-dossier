# Le parcours en 13 étapes

`<p>` est le préfixe des outils du site (voir SKILL.md). Les entrées sont données en JSON. Chaque outil du site répond `ok: true` ou un refus avec `message` (et souvent `champ`) : lis le message, corrige ce qu'il nomme, et seulement cela.

**Attendre une étape du site.** Après un dépôt, le site travaille en arrière-plan. Appelle `<p>-redaction-dossier-lire` `{ "dossier": N }` toutes les 15 à 30 secondes jusqu'à ce que `travail.etape` soit vide ; `travail.erreur` dit ce qui a échoué. Au-delà de 10 minutes sans avancer, arrête-toi et dis-le : le site n'a peut-être pas de tâche planifiée qui fait tourner son travail.

## 1. Préparer

- `<p>-redaction-reglages-lire` `{ "onglet": "general" }` puis `{ "onglet": "regles" }` : langue des articles, `ia_publier` (l'IA peut-elle demander la publication ?), mots interdits, ton, règles de contenu, style des images, images interdites.
- `<p>-redaction-gabarits-lister`, puis `<p>-redaction-gabarit-lire` `{ "gabarit": N }` : consignes, parties dans l'ordre, longueur visée, nombre d'images, sensibilité (faits divers, politique, vedettes : prudence renforcée).
- Si la personne n'a pas choisi de gabarit, prends celui qui correspond au sujet et dis lequel.
- **Concurrence** : une recherche web sur le sujet ; lis les 3 à 5 premiers articles pour voir les angles, les questions des lecteurs et ce qui manque. Note ces idées pour toi ; ne copie aucune phrase.

## 2. Créer le dossier

`<p>-redaction-dossier-creer` :

```json
{ "sujet": "…", "gabarit": 12, "langue": "fr", "expression": "expression visée pour Google", "sans_recherche": true }
```

`sans_recherche: true` : c'est toi qui cherches (la recherche du site coûterait). `notes` : seulement le point de vue que la personne t'a donné, jamais une idée à toi. Garde le numéro rendu (`dossier`).

## 3. Chercher les sources (recherche web en direct)

- 3 à 6 pages publiques en `https`, lisibles sans compte ni abonnement, d'éditeurs différents (le site compte les sources indépendantes par domaine).
- Préfère les sources primaires (organismes officiels, études, éditeurs reconnus) et récentes.
- Pour chaque fait : une phrase courte qui le dit, et la **phrase exacte de la page**, copiée mot pour mot (12 caractères au moins, 300 au plus). Pas de passage reconstitué, pas de phrase de deux paragraphes collés.
- Citations : seulement une phrase que la page met entre guillemets et attribue à une personne nommée ; `auteur` = nom et fonction tels que la page les donne ; courte (le site refuse au-delà de sa longueur maximale).

## 4. Déposer les sources

`<p>-redaction-dossier-sources-deposer` :

```json
{ "dossier": N, "sources": [
  { "url": "https://…", "titre": "…",
    "faits": [ { "texte": "Le fait en une phrase.", "passage": "La phrase exacte de la page." } ],
    "citations": [ { "texte": "phrase exacte entre guillemets dans la page", "auteur": "Nom, fonction" } ] } ] }
```

La réponse donne le **rang** de chaque page (`rangs`). Un fait se désigne ensuite `s<rang>f<n>` (n = sa place dans ta liste, dès 1), une citation `s<rang>c<n>`. Puis attends la fin de la relecture.

## 5. Lire ce qui a été écarté, corriger

`<p>-redaction-dossier-lire` : pour chaque source, `faits` (gardés), `citations`, `erreur` (page illisible ou refusée), et `ecartes` : chaque fait ou citation non gardé, avec son numéro et sa `raison` (passage introuvable, trop court, fait sans texte, citation vide, sans auteur, trop longue).

- Corrige chaque élément écarté **depuis la page** (rouvre-la), puis redépose **la même page** avec toute sa liste corrigée (`dossier-sources-deposer`) : elle garde son rang, ne prend pas de place de plus, et ses faits sont relus de nouveau.
- Un élément impossible à prouver : retire-le de ta liste. Une page en `erreur` : remplace-la par une autre page.
- Une page lue par le site lui-même ne se redépose pas.

## 6. Retenir les sources

`<p>-redaction-dossier-sources-retenir` `{ "dossier": N, "sources": [1, 2, 3] }` : les rangs des sources que l'article utilise.

## 7. Écrire le plan et le texte

`<p>-redaction-dossier-consigne` `{ "dossier": N }` donne le format exact, le gabarit et les parties : suis-le. En bref :

- `plan` : une partie par intertitre, dans l'ordre du gabarit : `{ "titre": "…", "partie": "nom de la partie du gabarit", "points": ["…"], "faits": ["s1f2"] }`, 12 parties au plus.
- `texte.tete` : `titre` (60 caractères au plus), `sous_titre`, `chapo` (liste de phrases), `seo_titre`, `seo_description` (155 caractères au plus), `resume` (réponse courte), `expressions` (secondaires), `rubrique` (une rubrique qui existe : `<p>-publication-rubriques-lister`).
- `texte.parties` : `{ "titre": "…", "blocs": [ … ] }`. Blocs : `paragraphe` (`phrases`), `liste`, `chiffres`, `sait` (ce qu'on sait, `connu` à faux pour ce qu'on ne sait pas), `faq` (`question`, `reponse`), chacun avec `elements` ; `citation` (`citation`: `"s1c1"`, `exergue` facultatif).
- **Chaque phrase** : `{ "texte": "…", "sources": ["s1f2"] }` avec les faits qui la prouvent. Une phrase sans fait passera au conditionnel ou sera signalée.
- La langue, la longueur, le ton et les mots interdits du site ; jamais une allégation de santé, de résultat ou de prix qui n'est pas dans un fait.

## 8. Second regard

Avant de déposer, relis ton texte comme un rédacteur en chef : chaque phrase est-elle vraiment dite par les faits cités (rien de plus, aucun chiffre arrondi autrement) ? Les intertitres suivent-ils le gabarit ? Aucune répétition, aucune phrase creuse, aucun mot interdit ? Corrige avant de déposer.

## 9. Déposer le texte

`<p>-redaction-dossier-texte-deposer` `{ "dossier": N, "plan": [ … ], "texte": { "tete": { … }, "parties": [ … ] } }`. Le site contrôle le texte puis écrit le **brouillon** (jamais publié). Attends ; `dossier-lire` donne alors `article` (le numéro du brouillon). Ce dépôt compte dans le plafond d'articles du jour du site.

## 10. Corriger les points

`<p>-redaction-article-controles-lire` `{ "article": A }` : `points` (bloquants et conseils), `relu`. `dossier-lire` donne aussi `controles.points` avec la phrase visée. Corrige dans ton texte et redépose (étape 9) ; un point « Relecture humaine obligatoire » est normal : il attend la personne.

## 11. Images

- Places : `dossier-lire` → `places` (0 = image principale, puis une par partie) ; le gabarit dit combien d'images.
- Pour chaque image : fais-la avec la génération d'images (`$imagegen`), en respectant le style et les interdits du site (étape 1) et ceux de `references/regles.md`. Enregistre-la dans ton dossier de travail, de préférence en **JPEG ou WebP** (un PNG reste un PNG sur le site, plus lourd ; si tu ne peux pas convertir, envoie le PNG et dis-le).
- Envoi : `vx-framework-create-media-upload` avec `filename`, `alt` (ce que montre l'image) et `attach_to` (le numéro de l'article). Il rend un lien à usage unique de 15 minutes et la commande d'envoi : lance-la depuis ton terminal avec le fichier. La réponse donne le numéro de l'image (`attachment`).
- Pose : `<p>-redaction-dossier-image-placer` `{ "dossier": N, "partie": 0, "image": I, "alt": "…" }`. Dans une place libre, la mention « Image générée par IA » est posée d'office ; pour **remplacer** une image déjà là, ajoute `"generee": true`. Pour défaire : la réponse donne l'appel inverse ; `"vider": true` libère une place (l'image reste dans la Médiathèque).
- Texte de remplacement plus tard : `<p>-redaction-dossier-image-legende`.

## 12. Bannières, image de partage, référencement

- `<p>-redaction-dossier-bannieres` `{ "dossier": N, "chercher": true }`, puis garde les articles vraiment liés (`garder`).
- Image de partage (réseaux sociaux) : une image 1200 × 630 faite comme à l'étape 11, envoyée, puis `<p>-seo-page-referencement-regler` `{ "fiche": A, "valeurs": { "seo_image": I } }` (avec accord : la personne l'approuve).
- Le titre et la description pour Google viennent de `texte.tete` (étape 7).

## 13. Compte rendu, puis publication demandée

- Dis à la personne : le numéro du dossier et de l'article, les sources retenues, ce qui a été écarté et pourquoi, les points restants, les images posées (et leur format), et ce qu'elle doit faire : **relire l'article en entier et cocher « Article relu »** dans la boîte « Rédaction » de l'article.
- Seulement après ce « Article relu », et seulement si `ia_publier` est allumé (étape 1) : `<p>-publication-article-publier` `{ "article": A }` (ou `"le": "2026-12-10T08:00:00-05:00"` pour programmer). La demande va dans « À approuver » ; une personne l'approuve. Elle est refusée si l'article a changé depuis la relecture (même une légende ou le référencement) : dans ce cas, la personne relit de nouveau.
- Ne touche plus à l'article entre « Article relu » et la publication.
