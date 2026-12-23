#!/usr/bin/env bash
# Checks a widget against docs/STYLE.md: what a script can see.
#   ./check-style.sh ~/.config/omarchy/plugins/ismoil.rtk [...]
# Exit 1 on any error; warnings are printed but do not fail.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
[ $# -ge 1 ] || { echo "usage: check-style.sh <widget-dir>..." >&2; exit 2; }
status=0
for dir in "$@"; do
  python3 -I - "$here" "$dir" <<'PY' || status=1
import sys, os, re, filecmp
kit, d = sys.argv[1], sys.argv[2]
name = os.path.basename(os.path.abspath(d))
errors, warns = [], []
def err(m): errors.append(m)
def warn(m): warns.append(m)

# kit/ is an exact copy of the kit
want = open(os.path.join(kit, "VERSION")).read().strip()
kv = os.path.join(d, "kit", "VERSION")
have = open(kv).read().strip() if os.path.exists(kv) else "none"
if have != want: err(f"kit {have}, expected {want}: run ./sync.sh")
else:
    for f in sorted(os.listdir(os.path.join(kit, "kit"))):
        p = os.path.join(d, "kit", f)
        if not os.path.exists(p) or not filecmp.cmp(os.path.join(kit, "kit", f), p, shallow=False):
            err(f"kit/{f} differs from the kit: never edit kit/ by hand")

qml = [f for f in ("Widget.qml", "Panel.qml") if os.path.exists(os.path.join(d, f))]
if not qml: err("no Widget.qml or Panel.qml")
for f in qml:
    src = open(os.path.join(d, f)).read()
    lines = src.split("\n")
    code = [(i + 1, l) for i, l in enumerate(lines) if not l.strip().startswith("//")]
    def find(rx): return [(n, l.strip()) for n, l in code if re.search(rx, l)]

    for n, l in find(r"slotSize:"):
        if "Metrics" in l or "canvasSize" in l: err(f"{f}:{n} slotSize adds the label's width; Omarchy 4.6 already does: use Style.bar.iconSlot")
    for n, l in find(r"contentWidth:\s*panel\.fittedContentWidth"):
        if "skin.popupWidth" not in l: err(f"{f}:{n} popup width must be skin.popupWidth or skin.popupWidthWide")
    for n, l in find(r"anchorItem:"):
        if "popupAnchor" not in l: err(f"{f}:{n} the popup hangs from the bar button: use Kit.PopupAnchor so it does not jump")
    if "KeyboardPanel" in src and "Kit.PopupAnchor" not in src: err(f"{f}: no Kit.PopupAnchor")
    if "Kit.Header" not in src: err(f"{f}: no Kit.Header")
    for n, l in find(r"sayBeside:\s*false"): err(f"{f}:{n} sayBeside: false: the words stand beside the figure, no third line")
    for n, l in find(r'(containsMouse|hovered|selected|pressed|highlighted).*"transparent"|"transparent".*(containsMouse|hovered)'):
        err(f"{f}:{n} a state fades from \"transparent\" (black): it flashes dark first; use Util.alpha(<the hover colour>, 0)")
    if "Kit.Signature" not in src: err(f"{f}: no Kit.Signature")
    if "Flickable" in src and "Kit.ScrollFade" not in src: err(f"{f}: a scrolling popup needs Kit.ScrollFade")
    for n, l in find(r"font\.pixelSize:\s*\d"): err(f"{f}:{n} pixel size as a number: use skin.small/body/strong/big/hero")
    for n, l in find(r"font\.bold:\s*.*(hover|highlight|selected|pressed|containsMouse)"):
        err(f"{f}:{n} bold follows a state: the text widens and jumps")
    for n, l in find(r"\bFlow\s*\{"):
        depth, body = 0, []
        for x in lines[n - 1:]:
            depth += x.count("{") - x.count("}")
            body.append(x)
            if depth <= 0 and len(body) > 1: break
        if "ActionButton" in "\n".join(body): warn(f"{f}:{n} buttons in a Flow: use Kit.ActionRow when they fit on one line")
    for n, l in find(r"color:\s*\"#[0-9a-fA-F]{3,8}\""): warn(f"{f}:{n} a fixed colour: take it from the Look")

print(f"{name}: " + ("ok" if not errors else f"{len(errors)} error(s)") + (f", {len(warns)} warning(s)" if warns else ""))
for m in errors: print("  error  " + m)
for m in warns: print("  warn   " + m)
sys.exit(1 if errors else 0)
PY
done
exit $status
