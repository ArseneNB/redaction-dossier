# Installer et relier Codex (pour la personne)

Sources lues le 5 décembre 2026, et pour le dossier des skills et `$skill-installer` le 8 décembre 2026 : documentation de Codex (learn.chatgpt.com/docs : CLI, auth, MCP, configuration, build skills, web search, image generation) et de VX (ai/setup/connecting-mcp-clients). Les mots de passe ne se donnent jamais à une IA : vous les saisissez vous-même.

Guide complet et à jour, avec l'installation en une commande : https://github.com/ArseneNB/redaction-dossier#readme

## 1. Installer Codex et se connecter

- Dans une nouvelle fenêtre PowerShell : `powershell -ExecutionPolicy ByPass -c "irm https://chatgpt.com/codex/install.ps1 | iex"` (ou, si Node.js est installé : `npm install -g @openai/codex`).
- Connexion : `codex login`, puis « Sign in with ChatGPT » dans le navigateur. Les tâches comptent alors dans votre abonnement ChatGPT, pas dans une clé d'API.

## 2. Poser le skill

En une commande, Windows (PowerShell) : `irm https://raw.githubusercontent.com/ArseneNB/redaction-dossier/main/install.ps1 | iex` ; macOS ou Linux : `curl -fsSL https://raw.githubusercontent.com/ArseneNB/redaction-dossier/main/install.sh | sh`. Relancer la commande met le skill à jour (l'ancienne version est rangée dans `.agents/skills-anciens/`, hors du dossier que Codex lit).

À la main : copiez le dossier `redaction-dossier` dans le dossier des skills de votre compte : `$HOME/.agents/skills/` selon la documentation, soit `%USERPROFILE%\.agents\skills\redaction-dossier\` sous Windows (chemin déduit, la page ne donne pas la forme Windows). Codex le voit seul (sinon, redémarrez-le) ; il le choisit quand la demande s'y prête, ou quand vous écrivez `$redaction-dossier`.

## 3. Préparer le site

1. Sur le site (une copie d'essai d'abord) : « VX > AI » : MCP allumé, et seulement les outils utiles exposés (Rédaction, Publication, les outils de Langues et du Référencement que le skill cite, `vx-framework/ping` et les médias). Sur le banc d'essai, le script `essais/mcp-copie.php … allumer` le fait.
2. Rédaction > Réglages > Général : décidez si l'IA peut demander la publication d'un article relu.
3. Votre profil d'administrateur sur ce site : « Mots de passe d'application », nom « Essai Codex », **Ajouter** ; copiez-le (il ne s'affiche qu'une fois).

## 4. Relier Codex au site sans écrire le mot de passe dans un fichier

Dans PowerShell, remplacez l'identifiant et le mot de passe (rien ne s'affiche à l'écran) :

```powershell
$id = Read-Host "Identifiant administrateur du site"
$mdp = Read-Host "Mot de passe d'application"
[Environment]::SetEnvironmentVariable("VX_MCP_AUTH", "Basic " + [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes("${id}:${mdp}")), "User")
```

Puis ajoutez à `%USERPROFILE%\.codex\config.toml` (adresse du site à adapter) :

```toml
web_search = "live"

[mcp_servers.vx]
url = "https://votre-site.example/wp-json/vx-framework/mcp"
env_http_headers = { "Authorization" = "VX_MCP_AUTH" }
tool_timeout_sec = 120
```

`env_http_headers` prend l'en-tête dans la variable d'environnement (VX : « keeping the credential out of files »). `web_search = "live"` donne la recherche web en direct (sinon `codex --search`). Fermez et rouvrez PowerShell, puis vérifiez : `codex mcp list` et `codex mcp get vx`.

## 5. Premier essai

Dans un dossier de travail vide : `codex`, puis par exemple :

> $redaction-dossier Vérifie la connexion avec vx-framework-ping, puis prépare un article sur « Les pivoines au jardin » avec le gabarit « Vulgarisation », jusqu'au brouillon à relire. Ne demande pas la publication avant que je te le dise.

Relisez ensuite l'article dans l'administration du site, cochez « Article relu », puis demandez la publication ; approuvez-la dans « À approuver ».

## 6. Après l'essai

Révoquez le mot de passe « Essai Codex » (profil, « Révoquer »), retirez la variable : `[Environment]::SetEnvironmentVariable("VX_MCP_AUTH", $null, "User")`, et éteignez le MCP s'il ne sert plus (`essais/mcp-copie.php … ranger` sur le banc).
