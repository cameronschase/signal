#!/usr/bin/env bash
# Export the PUBLIC key and put it on the page.
#   ./update-key.sh <fingerprint>
# Writes cameron-chase.asc and updates the fingerprint, the
# keys.openpgp.org link and the key block in index.html. Rerun after
# extending the key's expiry (the fingerprint stays the same).
set -euo pipefail
cd "$(dirname "$0")"

fpr="${1:?usage: ./update-key.sh <fingerprint>}"
fpr="${fpr// /}"
[[ "$fpr" =~ ^[0-9A-Fa-f]{40}$ ]] || { echo "error: expected a 40-hex-digit fingerprint" >&2; exit 1; }

# --export only ever outputs public key material.
gpg --armor --export-options export-minimal --export "$fpr" > cameron-chase.asc
grep -q 'BEGIN PGP PUBLIC KEY BLOCK' cameron-chase.asc || { echo "error: no public key exported for $fpr" >&2; exit 1; }
if grep -q 'PRIVATE KEY' cameron-chase.asc; then echo "error: refusing, private key material found" >&2; exit 1; fi

# Confirm the exported key really has this fingerprint.
gpg --show-keys --with-colons cameron-chase.asc | grep -q "^fpr:::::::::$(printf %s "$fpr" | tr a-f A-F):" || { echo "error: fingerprint mismatch" >&2; exit 1; }

python3 - "$fpr" <<'EOF'
import html, re, sys
fpr = sys.argv[1].upper()
spaced = " ".join(fpr[i:i+4] for i in range(0, 40, 4))
key = open("cameron-chase.asc").read().strip()
s = open("index.html").read()
s, n1 = re.subn(r'(<p class="fingerprint"[^>]*>).*?(</p>)', lambda m: m[1] + spaced + m[2], s, flags=re.S)
s, n2 = re.subn(r'(keys\.openpgp\.org/search\?q=)[^"]*', lambda m: m[1] + fpr, s)
s, n3 = re.subn(r'(<pre id="keyBlock">).*?(</pre>)', lambda m: m[1] + html.escape(key) + m[2], s, flags=re.S)
assert (n1, n2, n3) == (1, 1, 1), (n1, n2, n3)
open("index.html", "w").write(s)
print("fingerprint:", spaced)
EOF
