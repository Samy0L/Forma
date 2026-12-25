#!/usr/bin/env bash
# Caută chei, tokenuri și fișiere secrete în tot istoricul git (toate ramurile), fără unelte în plus.
# Rulare: bash tool/secrets_scan.sh   (din rădăcina proiectului)
#
# Afișează doar commit-ul, fișierul și începutul potrivirii (restul e ascuns), ca rezultatul să
# poată fi copiat fără să răspândească o cheie. Dacă apare ceva real: NU rescrie istoricul;
# schimbă cheia în consola serviciului, apoi scoate-o din cod.
#
# Valorile false din teste (`phc_abcd…`, DSN-ul `0123…@o4508000000000000`, PEM-urile „fals” /
# „AAAA”) apar intenționat și sunt filtrate mai jos.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
found=0

echo "== Fișiere sensibile comise vreodată"
files=$(git log --all --name-only --format= | sort -u | grep -iE \
  '(^|/)\.env|(^|/)env/|\.jks$|\.keystore$|key\.properties$|\.p8$|\.p12$|\.pem$|google-services\.json$|GoogleService-Info\.plist$|credentials|service[-_]account|signing_keys' \
  | grep -vx 'env/example.json' || true)
if [ -n "$files" ]; then echo "$files"; found=1; else echo "nimic"; fi

echo "== Chei și tokenuri în liniile adăugate"
patterns=(
  'sb_secret_[A-Za-z0-9_-]{10,}'
  'eyJ[A-Za-z0-9_-]{15,}\.[A-Za-z0-9_-]{15,}'
  '-----BEGIN [A-Z ]*PRIVATE KEY-----\\n[A-Za-z0-9+/]{40,}'
  'AIza[0-9A-Za-z_-]{30,}'
  'AKIA[0-9A-Z]{16}'
  'gh[pousr]_[A-Za-z0-9]{30,}'
  'github_pat_[A-Za-z0-9_]{20,}'
  'phx_[A-Za-z0-9]{20,}'
  'phc_[A-Za-z0-9]{20,}'
  'sntry[su]_[A-Za-z0-9]{20,}'
  'https://[0-9a-f]{20,}@o[0-9]+\.ingest'
  'postgres(ql)?://[^ "]*:[^ "@]{6,}@'
  '"private_key": *"-----BEGIN'
  '[a-z]{20}\.supabase\.co'
)
fakes='phc_abcd|phx_abcd|https://0123[0-9a-f]*@o4508000000000000'
for pattern in "${patterns[@]}"; do
  hits=$(git log --all -p --format='COMMIT %h' \
    | awk '/^COMMIT /{c=$2} /^\+\+\+ b\//{f=substr($0,7)} /^\+/{print c" "f": "$0}' \
    | grep -E -- "$pattern" | grep -vE -- "$fakes" || true)
  if [ -n "$hits" ]; then
    found=1
    echo "-- $pattern"
    echo "$hits" | grep -oE -- "^[0-9a-f]+ [^:]+: " | sort -u | while read -r where; do
      echo "   $where$(echo "$hits" | grep -F -- "$where" | grep -oE -- "$pattern" | head -1 | cut -c1-8)…"
    done
  fi
done

if [ "$found" = 0 ]; then echo "Niciun secret găsit."; else echo "Verifică potrivirile de mai sus."; exit 1; fi
