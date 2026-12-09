# Installe ou met à jour le skill « redaction-dossier » pour Codex (Windows, PowerShell).
#
#   irm https://raw.githubusercontent.com/ArseneNB/redaction-dossier/main/install.ps1 | iex
#
# Ce que fait ce script, et rien d'autre :
#   1. télécharge l'archive du dépôt public ArseneNB/redaction-dossier (branche main) par HTTPS ;
#   2. vérifie que le dossier « redaction-dossier » contient bien un SKILL.md de ce nom ;
#   3. le pose dans %USERPROFILE%\.agents\skills\redaction-dossier ;
#      une version déjà installée est d'abord rangée dans %USERPROFILE%\.agents\skills-anciens\ (hors du dossier que
#      Codex lit, pour qu'il ne voie jamais deux skills du même nom), jamais effacée.
# Il ne demande aucun mot de passe, ne lit aucune clé et ne touche ni à Codex ni à sa configuration.

$ErrorActionPreference = 'Stop'
$depot = 'ArseneNB/redaction-dossier'
$nom = 'redaction-dossier'
$archive = "https://github.com/$depot/archive/refs/heads/main.zip"
$skills = Join-Path $env:USERPROFILE '.agents\skills'
$cible = Join-Path $skills $nom
$travail = Join-Path ([IO.Path]::GetTempPath()) ("$nom-" + [Guid]::NewGuid().ToString('N'))

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    New-Item -ItemType Directory -Force -Path $travail | Out-Null
    $zip = Join-Path $travail 'depot.zip'
    Write-Host "Téléchargement de $archive"
    Invoke-WebRequest -Uri $archive -OutFile $zip -UseBasicParsing
    Expand-Archive -Path $zip -DestinationPath $travail -Force

    $source = Get-ChildItem -Path $travail -Directory | ForEach-Object { Join-Path $_.FullName $nom } | Where-Object { Test-Path (Join-Path $_ 'SKILL.md') } | Select-Object -First 1
    if (-not $source) { throw "Le dossier « $nom » avec son SKILL.md est introuvable dans l'archive." }
    $entete = Get-Content -Path (Join-Path $source 'SKILL.md') -TotalCount 5 -Encoding UTF8
    if (-not ($entete -match "^name:\s*$nom\s*$")) { throw "Le SKILL.md téléchargé ne porte pas le nom « $nom » : installation arrêtée." }

    New-Item -ItemType Directory -Force -Path $skills | Out-Null
    if (Test-Path $cible) {
        $anciens = Join-Path $env:USERPROFILE '.agents\skills-anciens'
        New-Item -ItemType Directory -Force -Path $anciens | Out-Null
        $garde = Join-Path $anciens ("$nom-" + (Get-Date -Format 'yyyyMMdd-HHmmss'))
        Move-Item -Path $cible -Destination $garde
        Write-Host "Ancienne version gardée dans $garde"
    }
    Copy-Item -Path $source -Destination $cible -Recurse
    Write-Host ""
    Write-Host "Skill installé : $cible"
    Write-Host "Redémarrez Codex, puis écrivez `$$nom dans votre demande (ou laissez Codex le choisir)."
    Write-Host "Pour relier Codex à votre site, suivez le guide : https://github.com/$depot#readme"
}
finally {
    if (Test-Path $travail) { Remove-Item -Path $travail -Recurse -Force -ErrorAction SilentlyContinue }
}
