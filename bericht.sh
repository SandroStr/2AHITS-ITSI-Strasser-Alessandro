#!/usr/bin/env bash
# bericht.sh – macht alles auf einmal:
#   1. holt die neueste Version von GitHub (git pull)
#   2. legt den Bericht von heute an (falls es ihn noch nicht gibt)
#   3. trägt alle Berichte in links.md ein (nur die, die noch fehlen)
#   4. committet und pusht alles
#   5. zeigt dir den Link zum Bericht
#
# Benutzung:
#   ./bericht.sh                    -> fragt nach Titel und Link
#   ./bericht.sh "Titel" "Link"     -> ohne Nachfragen
#   ./bericht.sh -l                 -> nur Links aktualisieren + pushen (kein neuer Bericht)

set -euo pipefail

# ---------- Einstellungen ----------
NAME="Alessandro Strasser"
KLASSE="3AHITS"
FACH="ITSE"
GRUPPE="2"
ORDNER="3AHITS_ITSE"
LINKDATEI="links.md"
STARTSEITE="README.md"
NUR_LINKS=0
[[ "${1:-}" == "-l" ]] && { NUR_LINKS=1; shift; }

# ---------- Ins Repo wechseln (egal von wo das Skript gestartet wird) ----------
cd "$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"

# ---------- User und Repo herausfinden ----------
if command -v gh >/dev/null && gh auth status >/dev/null 2>&1; then
    user=$(gh repo view --json owner --jq '.owner.login')
    repo=$(gh repo view --json name --jq '.name')
else
    url=$(git config --get remote.origin.url)
    url=${url%.git}
    repo=${url##*/}
    user=${url%/*}; user=${user##*[/:]}
fi
seite="https://${user,,}.github.io/$repo"

# ---------- 1. Pull ----------
echo "⬇️  Hole neueste Version ..."
git pull --quiet --rebase --autostash

# ---------- 2. Bericht von heute anlegen ----------
datum=$(date +"%Y-%m-%d")
datei="$ORDNER/$datum.md"
mkdir -p "$ORDNER"

if (( NUR_LINKS )); then
    :
elif [[ -f "$datei" ]]; then
    echo "📄 $datei gibt's schon, lass ich so."
else
    titel=${1:-}
    quelle=${2:-}
    [[ -z "$titel"  ]] && read -rp "Titel der Übung: " titel
    [[ -z "$quelle" ]] && read -rp "Link zur Angabe: " quelle

    cat > "$datei" <<EOF
# Arbeitsbericht

- **Klasse:** $KLASSE
- **Name:** $NAME
- **Fach:** $FACH
- **Gruppe:** $GRUPPE
- **Datum:** $(date +"%d.%m.%Y")
- **Titel:** $titel
- **Link:** <$quelle>

## Durchführung

### 1.

EOF
    echo "✅ $datei angelegt."
    if command -v code >/dev/null; then code "$datei" || true; fi
fi

# ---------- 3. links.md und Startseite aktualisieren ----------
[[ -f "$LINKDATEI" ]] || printf '# Meine Berichte (%s %s)\n\n' "$KLASSE" "$FACH" > "$LINKDATEI"
grep -q '^## Berichte' "$STARTSEITE" || printf '\n## Berichte\n\n' >> "$STARTSEITE"

# Datum aus dem Dateinamen holen (geht für 2026-12-03, 20261203 und 261203)
sortdatum() {
    local d=${1//-/}
    [[ ${#d} -eq 6 ]] && d="20$d"
    echo "$d"
}

for f in "$ORDNER"/*.md; do
    [[ -e "$f" ]] || continue
    base=$(basename "$f" .md)
    d=$(sortdatum "$base")
    [[ $d =~ ^[0-9]{8}$ ]] || continue
    echo "$d $f"
done | sort | while read -r d f; do
    link="$seite/${f%.md}.html"
    grep -qF "$link" "$LINKDATEI" && grep -qF "$link" "$STARTSEITE" && continue
    t=$(grep -m1 -E '(Titel|Aufgaben|Thema):' "$f" | sed -E 's/.*(Titel|Aufgaben|Thema):\**[[:space:]]*//' | tr -d '\r' | sed -E 's/[[:space:]]+$//' || true)
    [[ -z "$t" ]] && t="Bericht"
    zeile="- ${d:6:2}.${d:4:2}.${d:0:4} – [$t]($link)"
    for ziel in "$LINKDATEI" "$STARTSEITE"; do
        grep -qF "$link" "$ziel" || echo "$zeile" >> "$ziel"
    done
    echo "🔗 Eingetragen: $link"
done

# ---------- 4. Commit + Push ----------
git add -A
if git diff --cached --quiet; then
    echo "Nichts Neues zum Pushen."
else
    git commit --quiet -m "Bericht $datum"
    git push --quiet
    echo "⬆️  Gepusht."
fi

# ---------- 5. Links anzeigen ----------
echo
(( NUR_LINKS )) || echo "Bericht von heute:  $seite/$ORDNER/$datum.html"
echo "Startseite:         $seite/"
echo "Alle Links:         $seite/${LINKDATEI%.md}.html"
echo "(GitHub Pages braucht ca. 1-2 Minuten)"
