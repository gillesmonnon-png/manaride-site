#!/bin/bash
# Ajoute Cloudflare Web Analytics au site principal et au module de réservation.
# - garde une copie de sauvegarde datée de chaque fichier modifié
# - ne supprime rien
# - ne fait rien si le code est déjà présent
set -u
SNIPPET='<!-- Cloudflare Web Analytics --><script type='"'"'module'"'"' src='"'"'https://static.cloudflareinsights.com/beacon.min.js'"'"' data-cf-beacon='"'"'{"token": "c25b6f0edfd74dab9ca1a3e2a43dceec"}'"'"'></script><!-- End Cloudflare Web Analytics -->'
STAMP=$(date +%Y%m%d-%H%M%S)

for f in /var/www/manaquestexperience.com/index.html /var/www/manaquest-booking/index.html; do
  if [ ! -f "$f" ]; then
    echo "absent (ignoré) : $f"
    continue
  fi
  if grep -q cloudflareinsights "$f"; then
    echo "déjà en place : $f"
    continue
  fi
  if ! grep -q '</body>' "$f"; then
    echo "pas de </body> trouvé, rien modifié : $f"
    continue
  fi
  cp -p "$f" "$f.avant-analytics-$STAMP"
  SNIPPET="$SNIPPET" python3 - "$f" <<'PY'
import os, sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
i = s.rfind("</body>")
s = s[:i] + os.environ["SNIPPET"] + s[i:]
open(p, "w", encoding="utf-8").write(s)
PY
  if grep -q cloudflareinsights "$f"; then
    echo "OK statistiques ajoutées : $f (sauvegarde : $f.avant-analytics-$STAMP)"
  else
    echo "ÉCHEC sur $f, fichier d'origine dans $f.avant-analytics-$STAMP"
  fi
done
