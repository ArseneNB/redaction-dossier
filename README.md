# redaction-dossier : skill Codex pour le module « Rédaction »

Ce skill permet à **Codex** (OpenAI, compris dans un abonnement ChatGPT) de préparer un article sourcé de bout en bout sur un site WordPress équipé du module « Rédaction » : recherche web, sources et faits cités au passage exact, plan, texte, images, référencement, jusqu'au brouillon à relire, puis demande de publication avec accord. Il sait aussi traduire un article, faire la veille, préparer des lots, poser des liens internes, faire l'image de partage, utiliser les gabarits et remettre un article à jour.

Codex fait le travail avec ses propres outils : **le site ne paie aucun appel d'IA**. Le site reste juge : il relit chaque page citée, ne garde que les faits retrouvés mot pour mot, contrôle le texte et écrit le brouillon. **Une personne** relit l'article et coche « Article relu » ; Codex, jamais.

## Installation rapide du skill

**Windows** (PowerShell) :

```powershell
irm https://raw.githubusercontent.com/ArseneNB/redaction-dossier/main/install.ps1 | iex
```

**macOS ou Linux** (Terminal) :

```sh
curl -fsSL https://raw.githubusercontent.com/ArseneNB/redaction-dossier/main/install.sh | sh
```

Le script télécharge ce dépôt, vérifie le skill et le pose dans le dossier des skills de votre compte (`%USERPROFILE%\.agents\skills\redaction-dossier` sous Windows, `~/.agents/skills/redaction-dossier` ailleurs). Une version déjà installée est rangée dans `.agents/skills-anciens/` (hors du dossier que Codex lit, pour qu'il ne voie jamais deux skills du même nom), jamais effacée. Il ne demande aucun mot de passe et ne touche pas à Codex. Relancez la même commande pour mettre le skill à jour. Lisez les scripts avant de les lancer : [install.ps1](install.ps1), [install.sh](install.sh).

**Depuis Codex lui-même** : Codex a un installateur intégré, `$skill-installer`, que sa documentation dit capable de télécharger un skill depuis un autre dépôt. Vous pouvez lui écrire :

> $skill-installer installe le skill du dossier redaction-dossier de https://github.com/ArseneNB/redaction-dossier

La documentation ne précise pas la forme de lien attendue : si Codex n'y arrive pas, prenez la commande ci-dessus.

**À la main** : téléchargez ce dépôt (bouton « Code » puis « Download ZIP ») et copiez le dossier `redaction-dossier` dans le dossier des skills de votre compte.

Codex voit un skill nouveau tout seul ; s'il n'apparaît pas, redémarrez Codex.

## Guide complet, pas à pas

Les mots de passe ne se donnent jamais à une IA : vous les saisissez vous-même.

### 1. Installer Codex et vous connecter

- **Windows**, dans une nouvelle fenêtre PowerShell :
  `powershell -ExecutionPolicy ByPass -c "irm https://chatgpt.com/codex/install.ps1 | iex"`
- **macOS ou Linux** : `curl -fsSL https://chatgpt.com/codex/install.sh | sh`
- Avec Node.js : `npm install -g @openai/codex`

Puis : `codex login`, et « Sign in with ChatGPT » dans le navigateur. Les tâches comptent alors dans votre abonnement ChatGPT, pas dans une clé d'API.

### 2. Installer le skill

Voir « Installation rapide » ci-dessus.

### 3. Préparer le site (une copie d'essai d'abord)

1. Dans l'administration du site, **VX > AI** : allumez le MCP et n'exposez que les outils utiles : ceux de la Rédaction et de la Publication, les outils de Langues et du Référencement que le skill cite, `vx-framework/ping` et les outils des médias.
2. **Rédaction > Réglages > Général** : décidez si l'IA peut demander la publication d'un article relu (la publication passe toujours par votre accord dans « À approuver »).
3. Dans **votre profil** d'administrateur : section « Mots de passe d'application », nom « Codex », **Ajouter**. Copiez le mot de passe : il ne s'affiche qu'une fois.

### 4. Relier Codex au site, sans écrire le mot de passe dans un fichier

**Windows** : dans PowerShell, tapez vous-même l'identifiant et le mot de passe d'application :

```powershell
$id = Read-Host "Identifiant administrateur du site"
$mdp = Read-Host "Mot de passe d'application"
[Environment]::SetEnvironmentVariable("VX_MCP_AUTH", "Basic " + [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes("${id}:${mdp}")), "User")
```

**macOS ou Linux** : ajoutez à votre fichier de démarrage (`~/.zshrc` ou `~/.bashrc`) la ligne
`export VX_MCP_AUTH="Basic $(printf '%s' 'identifiant:mot de passe' | base64)"`, en remplaçant `identifiant:mot de passe`.

Puis ouvrez le fichier de configuration de Codex (`%USERPROFILE%\.codex\config.toml` sous Windows, `~/.codex/config.toml` ailleurs) et ajoutez, avec l'adresse de **votre** site :

```toml
web_search = "live"

[mcp_servers.vx]
url = "https://votre-site.example/wp-json/vx-framework/mcp"
env_http_headers = { "Authorization" = "VX_MCP_AUTH" }
tool_timeout_sec = 120
```

`env_http_headers` lit l'en-tête dans la variable d'environnement : le mot de passe ne figure dans aucun fichier. `web_search = "live"` donne à Codex la recherche web en direct (sinon, lancez `codex --search`).

Fermez et rouvrez la fenêtre, puis vérifiez : `codex mcp list` et `codex mcp get vx`.

### 5. Premier article

Dans un dossier de travail vide, lancez `codex`, puis écrivez par exemple :

> $redaction-dossier Vérifie la connexion avec vx-framework-ping, puis prépare un article sur « Les pivoines au jardin » avec le gabarit « Vulgarisation », jusqu'au brouillon à relire. Ne demande pas la publication avant que je te le dise.

Relisez l'article dans l'administration du site, cochez « Article relu », puis demandez la publication à Codex et approuvez-la dans « À approuver ».

### 6. Arrêter ou révoquer l'accès

- Révoquez le mot de passe d'application dans votre profil (« Révoquer »).
- Retirez la variable : sous Windows `[Environment]::SetEnvironmentVariable("VX_MCP_AUTH", $null, "User")`, ailleurs retirez la ligne `export` de votre fichier de démarrage.
- Éteignez le MCP dans **VX > AI** s'il ne sert plus.

## Contenu du dépôt

- `redaction-dossier/` : le skill (`SKILL.md` et ses références : parcours, usages, règles, installation).
- `install.ps1`, `install.sh` : les scripts d'installation.

Ce dépôt est publié depuis la référence du module « Rédaction » ; il est remplacé à chaque nouvelle version du module.
