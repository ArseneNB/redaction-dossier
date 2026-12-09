#!/bin/sh
# Installe ou met à jour le skill « redaction-dossier » pour Codex (macOS, Linux).
#
#   curl -fsSL https://raw.githubusercontent.com/ArseneNB/redaction-dossier/main/install.sh | sh
#
# Ce que fait ce script, et rien d'autre :
#   1. télécharge l'archive du dépôt public ArseneNB/redaction-dossier (branche main) par HTTPS ;
#   2. vérifie que le dossier « redaction-dossier » contient bien un SKILL.md de ce nom ;
#   3. le pose dans ~/.agents/skills/redaction-dossier ;
#      une version déjà installée est d'abord rangée dans ~/.agents/skills-anciens/ (hors du dossier que Codex lit,
#      pour qu'il ne voie jamais deux skills du même nom), jamais effacée.
# Il ne demande aucun mot de passe, ne lit aucune clé et ne touche ni à Codex ni à sa configuration.
set -eu

depot="ArseneNB/redaction-dossier"
nom="redaction-dossier"
archive="https://github.com/$depot/archive/refs/heads/main.tar.gz"
skills="$HOME/.agents/skills"
cible="$skills/$nom"
travail=$(mktemp -d)
trap 'rm -rf "$travail"' EXIT INT TERM

echo "Téléchargement de $archive"
curl -fsSL "$archive" -o "$travail/depot.tar.gz"
tar -xzf "$travail/depot.tar.gz" -C "$travail"

source=""
for d in "$travail"/*/"$nom"; do
  if [ -f "$d/SKILL.md" ]; then source="$d"; break; fi
done
[ -n "$source" ] || { echo "Le dossier « $nom » avec son SKILL.md est introuvable dans l'archive." >&2; exit 1; }
head -n 5 "$source/SKILL.md" | grep -Eq "^name:[[:space:]]*$nom[[:space:]]*$" || { echo "Le SKILL.md téléchargé ne porte pas le nom « $nom » : installation arrêtée." >&2; exit 1; }

mkdir -p "$skills"
if [ -e "$cible" ]; then
  mkdir -p "$HOME/.agents/skills-anciens"
  garde="$HOME/.agents/skills-anciens/$nom-$(date +%Y%m%d-%H%M%S)"
  mv "$cible" "$garde"
  echo "Ancienne version gardée dans $garde"
fi
cp -R "$source" "$cible"
echo ""
echo "Skill installé : $cible"
echo "Redémarrez Codex, puis écrivez \$$nom dans votre demande (ou laissez Codex le choisir)."
echo "Pour relier Codex à votre site, suivez le guide : https://github.com/$depot#readme"
