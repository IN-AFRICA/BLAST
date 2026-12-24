#!/usr/bin/env bash
# Installe ou met à jour Blast sur cPanel.
#
#   cd ~/blast_app && bash deploy.sh
#
# Un zip « blast-….zip » posé dans ce dossier ou dans ~ est extrait, puis supprimé.
# Le fichier .env, les documents et la base ne viennent jamais du zip.

set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$APP_DIR"

etape() { printf '\n==> %s\n' "$1"; }
echec() { printf '\nÉCHEC : %s\n' "$1"; exit 1; }
valeur() { grep -E "^$1=" .env | tail -n 1 | cut -d= -f2- | tr -d "\"'\r" || true; }

etape "Environnement Python"
if [ -z "${VENV_ACTIVATE:-}" ]; then
  VENV_ACTIVATE="$(ls -d "$HOME/virtualenv/$(basename "$APP_DIR")"/*/bin/activate 2>/dev/null | sort -V | tail -n 1 || true)"
fi
[ -n "$VENV_ACTIVATE" ] && [ -f "$VENV_ACTIVATE" ] \
  || echec "créez d’abord l’application dans cPanel (Setup Python App), avec « $(basename "$APP_DIR") » comme dossier."
# shellcheck disable=SC1090
source "$VENV_ACTIVATE"
python --version
python -c 'import sys; sys.exit(sys.version_info < (3, 12))' || echec "choisissez Python 3.12 ou plus dans Setup Python App (3.14 conseillé)."

ZIP="$(ls -t "$APP_DIR"/blast-*.zip "$HOME"/blast-*.zip 2>/dev/null | head -n 1 || true)"
if [ -n "$ZIP" ]; then
  etape "Extraction de $ZIP"
  # Les fichiers retirés d’une version à l’autre ne doivent pas rester.
  rm -rf "$APP_DIR/apps" "$APP_DIR/common" "$APP_DIR/config" "$APP_DIR/gabarits" "$APP_DIR/web"
  python -m zipfile -e "$ZIP" "$APP_DIR"
  rm -f "$ZIP"
  # Le script vient peut-être de changer : on repart avec le nouveau.
  exec bash "$APP_DIR/deploy.sh"
fi

if [ ! -f .env ]; then
  etape "Création du fichier .env"
  python - "$HOME/blast_fichiers" <<'PY'
import os, re, secrets, sys
texte = open(".env.example", encoding="utf-8").read()
for nom, valeur in [
    ("SECRET_KEY", secrets.token_urlsafe(50)),
    ("CLE_CHIFFREMENT", secrets.token_urlsafe(50)),
    ("FICHIERS_ROOT", sys.argv[1]),
]:
    texte = re.sub(rf"^{nom}=$", f"{nom}={valeur}", texte, flags=re.M)
with open(os.open(".env", os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600), "w", encoding="utf-8") as sortie:
    sortie.write(texte)
PY
  printf 'Remplissez les 4 premières lignes de %s/.env, puis relancez : bash deploy.sh\n' "$APP_DIR"
  exit 0
fi
chmod 600 .env

for nom in DATABASE_MOT_DE_PASSE EMAIL_MOT_DE_PASSE SECRET_KEY CLE_CHIFFREMENT FICHIERS_ROOT; do
  [ -n "$(valeur "$nom")" ] || echec "$nom est vide dans .env."
done
case "$(valeur DATABASE_URL)" in
  *UTILISATEUR@*|*/BASE) echec "remplacez UTILISATEUR et BASE dans DATABASE_URL, dans .env." ;;
esac
[ -n "$(valeur EXPEDITEUR_ADRESSE)" ] || echo "À VOIR  EXPEDITEUR_ADRESSE est vide : l’adresse postale manquera au bas des messages."

etape "Dépendances"
# L’hébergeur limite le nombre de fichiers : ni cache, ni copies compilées d’avance.
PIP="pip install --quiet --disable-pip-version-check --prefer-binary --no-cache-dir --no-compile"
if ! $PIP -r requirements.txt; then
  printf '\nDossiers qui contiennent le plus de fichiers :\n'
  du --inodes -d 2 "$HOME" 2>/dev/null | sort -rn | head -n 15 || true
  echec "les dépendances ne sont pas installées. Si le message parle de quota, supprimez des fichiers inutiles, puis relancez."
fi
python -c 'import zoneinfo; zoneinfo.ZoneInfo("Africa/Lubumbashi")' 2>/dev/null || $PIP tzdata
echo "Installées."

etape "Vérification de Django"
python manage.py check

etape "Base de données"
TABLES="$(python manage.py shell -v 0 -c '
from django.db import DatabaseError, connection
try:
    print(len(connection.introspection.table_names()))
except DatabaseError as erreur:
    print(erreur)
' | tail -n 1)"
case "$TABLES" in
  0) ;;
  *[!0-9]*|"") echec "la base ne répond pas. Vérifiez DATABASE_URL et DATABASE_MOT_DE_PASSE dans .env.
$TABLES" ;;
  *) python manage.py sauvegarder ;;
esac
python manage.py preparer_base

COMPTES="$(python manage.py shell -v 0 -c 'from apps.accounts.models import Utilisateur; print(Utilisateur.objects.count())' | tail -n 1)"
if [ "$COMPTES" = 0 ]; then
  etape "Premier administrateur"
  read -r -p "Adresse e-mail : " ADMIN_EMAIL
  read -r -p "Nom complet : " ADMIN_NOM
  python manage.py creer_admin "$ADMIN_EMAIL" "$ADMIN_NOM"
fi

etape "E-mails"
MAILS=0
python manage.py verifier_envoi || MAILS=1

etape "Tâches automatiques"
PYTHON="$(command -v python)"
MARQUE="# blast"
TACHES="*/5 * * * * cd $APP_DIR && $PYTHON manage.py moteur --duree 240 >> $APP_DIR/moteur.log 2>&1 $MARQUE
30 2 * * * cd $APP_DIR && $PYTHON manage.py sauvegarder >> $APP_DIR/moteur.log 2>&1 $MARQUE"
if command -v crontab >/dev/null; then
  { crontab -l 2>/dev/null | grep -v "$MARQUE\$" || true; printf '%s\n' "$TACHES"; } | crontab -
  echo "Envoi des campagnes toutes les 5 minutes, sauvegarde chaque nuit."
else
  printf 'À ajouter dans cPanel, Cron Jobs :\n%s\n' "$TACHES"
fi

etape "Redémarrage"
mkdir -p tmp
touch tmp/restart.txt
echo "Demandé."

etape "Contrôle du site"
ADRESSE="$(valeur URL_PUBLIQUE)"
SOUCIS=0
controler() {
  local code
  code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 30 "$ADRESSE$1" || true)"
  if [ "$code" = "$2" ] || [ "$code" = "${3:-$2}" ]; then
    echo "OK      $ADRESSE$1"
  else
    echo "À VOIR  $ADRESSE$1 : $code au lieu de $2"
    SOUCIS=1
  fi
}
controler / 200
controler /confidentialite 200
controler /api/v1/contacts 401
# Refusé par Django, ou avant lui par le serveur de l’hébergeur.
controler /.env 404 403

[ "$MAILS" = 0 ] || printf '\nLes e-mails ne sont pas prêts : corrigez .env, puis « python manage.py verifier_envoi ».\n'
if [ "$SOUCIS" = 1 ]; then
  printf '\nDans cPanel, Setup Python App, cliquez Restart, puis relancez ce script.\nLes erreurs sont dans %s/stderr.log.\n' "$APP_DIR"
fi
[ "$MAILS$SOUCIS" = 00 ] || exit 1
printf '\nTerminé. Blast est en ligne : %s\n' "$ADRESSE"
