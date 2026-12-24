#!/bin/sh
# Vydanie Piprlnd: tarball z gitu, sha256, nahratie na R2.
# Aktualna verzia je vzdy piprlnd-current.tar.gz na files.kacmar.online.
set -eu
DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
cd "$DIR"
VER="$(cat VERSION)"
OUT="${TMPDIR:-/tmp}/piprlnd-release"
mkdir -p "$OUT"
git archive --format=tar.gz --prefix="piprlnd-$VER/" -o "$OUT/piprlnd-$VER.tar.gz" HEAD
cp "$OUT/piprlnd-$VER.tar.gz" "$OUT/piprlnd-current.tar.gz"
(cd "$OUT" && sha256sum piprlnd-current.tar.gz > piprlnd-current.tar.gz.sha256 \
  && sha256sum "piprlnd-$VER.tar.gz" > "piprlnd-$VER.tar.gz.sha256")
ls -l "$OUT"
if command -v wrangler >/dev/null 2>&1; then
  for f in "piprlnd-$VER.tar.gz" "piprlnd-$VER.tar.gz.sha256" \
           piprlnd-current.tar.gz piprlnd-current.tar.gz.sha256; do
    wrangler r2 object put "files/piprlnd/$f" --file "$OUT/$f" --remote
  done
  echo "Nahraté: https://files.kacmar.online/piprlnd/piprlnd-current.tar.gz"
else
  echo "wrangler nie je, tarball je v $OUT, na R2 ho treba nahrat rucne."
fi
