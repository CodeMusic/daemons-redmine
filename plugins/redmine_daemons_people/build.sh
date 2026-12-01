#!/bin/sh
# Make this plugin's data/ on the server: daemons.json (each daemon's number, name and types, and the types' colours)
# and sprites/<id>.png (its front sprite), from the companion's INDEX cards and DAEMONS' own sprites -- the same two
# places EUDAIMONIA's picker reads, so a daemon's id here is its id there. Nothing it writes is committed.
#
#   ./build.sh <daemons-companion checkout> <DAEMONS checkout> [<data dir>]
#
# Run it again whenever the daemons change; Redmine reads the new file without a restart.
set -eu
[ $# -ge 2 ] || { echo "usage: $0 <daemons-companion checkout> <DAEMONS checkout> [<data dir>]" >&2; exit 2; }
out="${3:-$(cd "$(dirname "$0")" && pwd)/data}"
exec python3 - "$1/server/data/index_cards.json" "$2" "$out" <<'PY'
import json, os, shutil, sys

cards_file, daemons_root, out = sys.argv[1:4]
with open(cards_file, encoding="utf-8") as f:
    data = json.load(f)
colours = data.get("type_colours", {})

new = out.rstrip("/") + ".new"
shutil.rmtree(new, ignore_errors=True)
os.makedirs(os.path.join(new, "sprites"))

daemons, missing, names = [], [], {}
for key, card in data.get("cards", {}).items():
    front = (card.get("art") or {}).get("front")
    if not (key.isdigit() and card.get("name") and front and card.get("types")):
        continue
    source = os.path.join(daemons_root, front)
    if not os.path.isfile(source):
        missing.append(card["name"])
        continue
    shutil.copyfile(source, os.path.join(new, "sprites", key + ".png"))
    daemons.append({"id": int(key), "number": card.get("number", ""), "name": card["name"], "types": card["types"]})
    names.setdefault(card["name"].upper(), []).append(int(key))
daemons.sort(key=lambda d: d["id"])

first = {d["types"][0] for d in daemons}
types = [{"name": t, "colour": c} for t, c in colours.items() if t in first]
types += [{"name": t, "colour": "#555555"} for t in sorted(first - set(colours))]
with open(os.path.join(new, "daemons.json"), "w", encoding="utf-8") as f:
    json.dump({"types": types, "daemons": daemons}, f, ensure_ascii=False)

old = out.rstrip("/") + ".old"
shutil.rmtree(old, ignore_errors=True)
if os.path.isdir(out):
    os.rename(out, old)
os.rename(new, out)
shutil.rmtree(old, ignore_errors=True)

print(f"{len(daemons)} daemons in {len(types)} types -> {out}")
if missing:
    print(f"no sprite found for {len(missing)}: {', '.join(missing[:8])}{' ...' if len(missing) > 8 else ''}")
twice = [n for n, ids in names.items() if len(ids) > 1]
if twice:
    print(f"a name held by more than one daemon (the lower number is used): {', '.join(twice)}")
PY
