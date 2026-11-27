#!/bin/sh
# Make the CodeMusic-Daemons theme in a Redmine themes folder (T-660): RE-classic-r6, which must already be there,
# copied, with daemons.css laid over its stylesheet and our images and favicon added. RE-classic is
# redmine-evolution.com's and stays out of this repository; only our layer is here.
#   build.sh <themes folder>        e.g. build.sh ~/musai-services/redmine/themes
set -eu
here=$(cd "$(dirname "$0")" && pwd)
themes=${1:?usage: build.sh <themes folder>}
base="$themes/RE-classic-r6"; out="$themes/CodeMusic-Daemons"
[ -f "$base/stylesheets/application.css" ] || { echo "no RE-classic-r6 in $themes" >&2; exit 1; }
rm -rf "$out.new"; cp -R "$base" "$out.new"
cat "$here/daemons.css" >> "$out.new/stylesheets/application.css"
cp "$here"/images/*.svg "$out.new/images/"
cp "$here/favicon/favicon.ico" "$out.new/favicon/favicon.ico"
rm -rf "$out"; mv "$out.new" "$out"; chmod -R u+rwX,go+rX "$out"
echo "made $out from $(basename "$base") + daemons.css ($(git -C "$here" rev-parse --short HEAD 2>/dev/null || echo uncommitted))"
