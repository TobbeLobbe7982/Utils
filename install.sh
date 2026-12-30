#!/usr/bin/env bash
# Utils installer: link executable programs from subdirectories into ~/bin.
# Usage: ./install.sh [--dry-run]
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
BIN_DIR="$HOME/bin"
CONFIG_FILE="$REPO_DIR/install.conf"
DRY_RUN=false

if (( $# > 1 )); then
    echo "Användning: $0 [--dry-run]" >&2
    exit 2
fi
if (( $# == 1 )); then
    case "$1" in
        --dry-run) DRY_RUN=true ;;
        *) echo "Okänt argument: $1" >&2; exit 2 ;;
    esac
fi

if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "[FEL] Konfigurationsfil saknas: $CONFIG_FILE" >&2
    exit 1
fi

# .git is always excluded. The config contains plain directory names,
# one per line; blank lines and lines beginning with # are ignored.
EXCLUDE_DIRS=(.git)
while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    # Trim leading/trailing whitespace.
    line="${line#"${line%%[![:space:]]*}"}"
    line="${line%"${line##*[![:space:]]}"}"
    [[ -z "$line" || "$line" == \#* ]] && continue
    if [[ "$line" == '.' || "$line" == '..' || "$line" == */* ]]; then
        echo "[FEL] Ogiltigt katalognamn i install.conf: $line" >&2
        exit 1
    fi
    EXCLUDE_DIRS+=("$line")
done < "$CONFIG_FILE"

# GNU find: global options first. Prune excluded directories before
# considering executable regular files in repository subdirectories.
FIND_ARGS=("$REPO_DIR" '(')
for i in "${!EXCLUDE_DIRS[@]}"; do
    (( i == 0 )) || FIND_ARGS+=( -o )
    FIND_ARGS+=( -type d -name "${EXCLUDE_DIRS[$i]}" )
done
FIND_ARGS+=( ')' -prune -o -type f -executable -path "$REPO_DIR/*/*" -print0 )

installed=0
existing=0
skipped=0
errors=0

echo "Repository: $REPO_DIR"
echo "Länkkatalog: $BIN_DIR"
echo "Konfiguration: $CONFIG_FILE"
if $DRY_RUN; then
    echo "Läge: DRY RUN (inga ändringar görs)"
else
    mkdir -p -- "$BIN_DIR"
fi

while IFS= read -r -d '' file; do
    name="${file##*/}"
    target="$BIN_DIR/$name"

    if [[ -L "$target" ]]; then
        if [[ "$(readlink -f -- "$target" || true)" == "$file" ]]; then
            echo "[OK] $name"
            ((existing+=1))
        else
            echo "[SKIP] $name: annan eller trasig länk finns redan"
            ((skipped+=1))
        fi
    elif [[ -e "$target" ]]; then
        echo "[SKIP] $name: fil eller katalog finns redan"
        ((skipped+=1))
    elif $DRY_RUN; then
        echo "[PLAN] $target -> $file"
        ((installed+=1))
    elif ln -s -- "$file" "$target"; then
        echo "[INSTALL] $name"
        ((installed+=1))
    else
        echo "[FEL] Kunde inte skapa länk för $name" >&2
        ((errors+=1))
    fi
done < <(find "${FIND_ARGS[@]}")

echo "Klart. Nya/planerade: $installed, befintliga: $existing, överhoppade: $skipped, fel: $errors"
case ":$PATH:" in
    *":$BIN_DIR:"*) echo "[OK] ~/bin finns i PATH" ;;
    *) echo '[INFO] ~/bin saknas i PATH. Lägg till export PATH="$HOME/bin:$PATH" i ~/.bashrc' ;;
esac
(( errors == 0 ))
