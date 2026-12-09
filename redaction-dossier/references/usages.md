# Les autres usages

`<p>` est le préfixe des outils du site. Ces usages suivent les mêmes règles que le parcours (`regles.md`) : tu fais le travail, le site contrôle, une personne relit et approuve.

**Gestes qui font payer le site** (son propre service d'IA, ses recherches, ses images) : `<p>-redaction-dossier-chercher`, `-dossier-lire-sources`, `-dossier-relire-echecs`, `-dossier-plan-proposer`, `-dossier-rediger`, `-dossier-controler`, `-dossier-images-faire`, `-dossier-image-refaire`, `-sujet-article`, `-sujet-breve`, `-sujet-brouillon-auto`, `-veille-revue`, `-lot-creer`, `<p>-langues-copie-traduire-auto`, `-textes-traduire-auto`, `-image-generer`, `<p>-seo-image-partage-generer`, `<p>-publication-article-image-generer`. **Ne les appelle que si la personne le demande**, après `<p>-redaction-budget-lire`.

## 1. Traduire un article

1. `<p>-langues-copie-creer` `{ "fiche": A, "langue": "en" }` : une copie en brouillon, reliée à l'original (rend la copie existante si elle existe).
2. `<p>-publication-article-lire` `{ "article": C }` sur la copie : son titre, son texte (blocs de l'éditeur), son extrait.
3. Traduis toi-même : seulement le texte visible ; garde chaque balise, commentaire de bloc (`<!-- wp:… -->`), lien, renvoi de source et raccourci tels quels. Une citation reste dans sa langue d'origine, avec sa traduction entre parenthèses si le gabarit le permet. Le glossaire du site (mots à ne pas traduire, traductions imposées) : `<p>-langues-reglages-lire` sans entrée pour voir les onglets, puis avec l'onglet du glossaire ; les consignes de traduction du site sont dans le même outil.
4. `<p>-publication-article-modifier` `{ "article": C, "titre": "…", "texte": "…", "extrait": "…" }` ; champs de la Publication (sous-titre, sources) : `<p>-publication-article-regler` ; titre et description pour Google : `<p>-seo-page-referencement-regler` (avec accord).
5. Une personne relit la copie ; sa publication suit l'étape 13 du parcours.

## 2. Veille

- `<p>-redaction-sujets-lister` `{ "vue": "a_regarder" }` (ou `touche` : ceux qui touchent les sujets du site), `<p>-redaction-sujet-lire` `{ "sujet": S }`.
- Trier : `<p>-redaction-sujet-retenir`, `-sujet-ecarter`, `-sujets-ecarter` `{ "sujets": [ … ] }`, `-sujet-remettre`.
- Écrire sur un sujet retenu : suis le parcours (dossier créé par toi, `sans_recherche`), avec la page du sujet comme une source parmi d'autres, jamais la seule ; respecte ce que chaque flux permet (`echos[].droit` : veille seulement, citation courte, reprise).

## 3. Lots

Un « lot » pour toi : plusieurs sujets donnés par la personne, chacun mené par le parcours complet, **un dossier à la fois**, avec un compte rendu par article. `<p>-redaction-lots-lister` et `-lot-lire` montrent les lots du site ; `-lot-creer` fait rédiger le site lui-même (payant, avec accord) : seulement sur demande.

## 4. Liens internes

- `<p>-seo-liens-internes-lire` (pages orphelines, liens cassés, pages les plus reliées) et `<p>-seo-expressions-lire` (expression visée de chaque page).
- Dans un brouillon, **avant** la relecture : `<p>-seo-seo-lien` `{ "objet": A, "page": P }` pose un lien vers la page P sur la première fois que son expression paraît (avec accord). Deux à cinq liens utiles, jamais forcés.
- Une idée de lien sans intérêt : `<p>-seo-lien-idee-ecarter` `{ "texte": "…" }`.

## 5. Image de partage

Une image 1200 × 630, faite et envoyée comme au parcours (étape 11), puis `<p>-seo-page-referencement-regler` `{ "fiche": A, "valeurs": { "seo_image": I } }` (avec accord). Avant la relecture pour un brouillon ; pour un article déjà en ligne, la personne approuve le changement.

## 6. Gabarits

`<p>-redaction-gabarits-lister`, `-gabarit-lire`, puis sur demande : `-gabarit-creer` (titre, famille, sensibilité, consignes, parties une par ligne avec « (facultatif) » à la fin si besoin, format, type schema.org, mots, images ; les valeurs permises sont dans le schéma de l'outil), `-gabarit-modifier`, `-gabarit-dupliquer`, `-gabarit-archiver`, `-gabarit-remettre`. Un gabarit livré par le site se duplique plutôt que de se modifier.

## 7. Remettre à jour un article publié

1. `<p>-publication-article-lire` `{ "article": A }` : état, contrôles, version de travail éventuelle.
2. Cherche ce qui a changé (recherche web en direct) ; chaque fait nouveau a sa source, ajoutée à la liste « Sources » (`<p>-publication-article-regler`, champ `sources`) et citée dans le texte comme les autres.
3. `<p>-publication-article-modifier` sur l'article en ligne : le site crée une **version de travail**, jamais visible avant d'être relue.
4. Une erreur corrigée se dit au lecteur : une ligne dans le champ `corrections` (`article-regler`), datée.
5. La personne relit ; `<p>-publication-article-modification-appliquer` (avec accord) remplace l'article en ligne.
