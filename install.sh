#!/usr/bin/env bash
# Install executable utilities from this repository into ~/bin as symlinks.
# Usage: ./install.sh [--dry-run]
set -euo pipefail

EXCLUDE_DIRS=(.git tests development archive Netspeed)
REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
BIN_DIR="$HOME/bin"
DRY_RUN=false

if (( $# > 1 )); then
    echo "Anvandning: $0 [--dry-run]" >&2
    exit 2
fi
if (( $# == 1 )); then
    case "$1" in
        --dry-run) DRY_RUN=true ;;
        *) echo "Okant argument: $1" >&2; exit 2 ;;
    esac
fi

find_args=("$REPO_DIR")
if (( ${#EXCLUDE_DIRS[@]} > 0 )); then
    find_args+=( '(' )
    for i in "${!EXCLUDE_DIRS[@]}"; do
        (( i == 0 )) || find_args+=( -o )
        find_args+=( -type d -name "${EXCLUDE_DIRS[$i]}" )
    done
    find_args+=( ')' -prune -o )
fi
find_args+=( -type f -executable -print0 )

installed=0
existing=0
skipped=0
errors=0

echo "Repository: $REPO_DIR"
echo "Lankkatalog: $BIN_DIR"
$DRY_RUN && echo "Lage: DRY RUN (inga andringar)"

if ! $DRY_RUN; then
    mkdir -p -- "$BIN_DIR"
fi

while IFS= read -r -d '' file; do
    # Ignorera filer direkt i repositoryts rot
    if [[ "$(dirname "$file")" == "$REPO_DIR" ]]; then
        continue
    fi

    name="${file##*/}"
    target="$BIN_DIR/$name"

    if [[ -L "$target" ]]; then
        if [[ "$(readlink -f -- "$target" || true)" == "$file" ]]; then
            echo "[OK] $name"
            ((existing+=1))
        else
            echo "[SKIP] $name: annan eller trasig lank finns redan"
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
        echo "[FEL] Kunde inte skapa lank for $name" >&2
        ((errors+=1))
    fi
done < <(find "${find_args[@]}")

echo "Klart. Nya/planerade: $installed, befintliga: $existing, overhoppade: $skipped, fel: $errors"
case ":$PATH:" in
    *":$BIN_DIR:"*) echo "[OK] ~/bin finns i PATH" ;;
    *) echo '[INFO] ~/bin saknas i PATH. Lagg till export PATH="$HOME/bin:$PATH" i ~/.bashrc' ;;
esac
(( errors == 0 ))
