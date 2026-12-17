#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
upstream=drawthingsai/draw-things-community
asset=gRPCServerCLI-macOS
formula=Formula/drawthings-server.rb
metadata=$(gh api "repos/$upstream/releases/latest" --jq '. as $r | .assets[] | select(.name=="gRPCServerCLI-macOS") | [$r.tag_name, .digest] | @tsv')
[[ -n $metadata && $metadata != *$'\n'* ]] || { echo "No se encontró un único $asset"; exit 1; }
IFS=$'\t' read -r tag digest <<< "$metadata"
[[ $tag =~ ^v[0-9]+([.][0-9]+)+$ && $digest =~ ^sha256:[a-f0-9]{64}$ ]] || { echo "Versión o SHA-256 inválido"; exit 1; }
version=${tag#v}
hash=${digest#sha256:}
if [[ -f $formula ]] && grep -Fqx "  version \"$version\"" "$formula"; then
  grep -Fqx "  sha256 \"$hash\"" "$formula" || { echo "Ha cambiado el hash de $tag"; exit 1; }
  echo "Ya está actualizado a $tag"
  exit 0
fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
gh release download "$tag" -R "$upstream" --pattern "$asset" --dir "$tmp"
(cd "$tmp" && printf '%s  %s\n' "$hash" "$asset" | shasum -a 256 -c -)
sed -e "s/@VERSION@/$version/g" -e "s/@SHA@/$hash/g" scripts/formula.rb.in > "$tmp/formula"
mv "$tmp/formula" "$formula"
echo "Fórmula preparada para $tag"
