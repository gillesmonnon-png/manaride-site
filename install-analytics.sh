#!/bin/bash
# Ajoute Cloudflare Web Analytics aux sites hébergés sur le VPS.
# - garde une copie de sauvegarde datée de chaque fichier modifié
# - ne supprime rien
# - ne fait rien si le code est déjà présent
set -u
STAMP=$(date +%Y%m%d-%H%M%S)
TOKEN_MANAQUEST=c25b6f0edfd74dab9ca1a3e2a43dceec
TOKEN_SKIPPERLOG=2fb13ce464744adba0b70911b384674a

add() {
  local f=$1 token=$2
  if [ ! -f "$f" ]; then
    echo "absent (ignoré) : $f"
    return
  fi
  if grep -q cloudflareinsights "$f"; then
    echo "déjà en place : $f"
    return
  fi
  if ! grep -q '</body>' "$f"; then
    echo "pas de </body> trouvé, rien modifié : $f"
    return
  fi
  cp -p "$f" "$f.avant-analytics-$STAMP"
  TOKEN="$token" python3 - "$f" <<'PY'
import os, sys
p = sys.argv[1]
snippet = ("<!-- Cloudflare Web Analytics --><script type='module' "
           "src='https://static.cloudflareinsights.com/beacon.min.js' "
           "data-cf-beacon='{\"token\": \"%s\"}'></script>"
           "<!-- End Cloudflare Web Analytics -->") % os.environ["TOKEN"]
s = open(p, encoding="utf-8").read()
i = s.rfind("</body>")
s = s[:i] + snippet + s[i:]
open(p, "w", encoding="utf-8").write(s)
PY
  if grep -q cloudflareinsights "$f"; then
    echo "OK statistiques ajoutées : $f (sauvegarde : $f.avant-analytics-$STAMP)"
  else
    echo "ÉCHEC sur $f, fichier d'origine dans $f.avant-analytics-$STAMP"
  fi
}

add /var/www/manaquestexperience.com/index.html "$TOKEN_MANAQUEST"
add /var/www/manaquest-booking/index.html "$TOKEN_MANAQUEST"
add /var/www/skipperlog/index.html "$TOKEN_SKIPPERLOG"
