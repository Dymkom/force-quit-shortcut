#!/usr/bin/env bash
set -euo pipefail

DOMAIN="force-quit-shortcut"
PO_DIR="po"
OUT_DIR=".New"
ZIP_NAME="${DOMAIN}.zip"

# 1. Clean previous build
rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR"

# 2. Prepare files for release
rsync -a ./ "$OUT_DIR/" \
    --exclude=".git/" \
    --exclude=".gitignore" \
    --exclude=".github/" \
    --exclude="$OUT_DIR/" \
    --exclude="$PO_DIR/" \
    --exclude="images/" \
    --exclude="locale/" \
    --exclude="README.md" \
    --exclude="ЧИТАНКА.md" \
    --exclude="update-translations.sh" \
    --exclude="build-release.sh" \
    --exclude="*.zip"

# 3. Compile .po files to .mo
if [ -d "$PO_DIR" ]; then
    for po_file in "$PO_DIR"/*.po; do
        [ -f "$po_file" ] || continue
        lang=$(basename "$po_file" .po)
        mo_dir="$OUT_DIR/locale/$lang/LC_MESSAGES"
        mkdir -p "$mo_dir"
        echo "Compiling [$lang] -> $mo_dir/$DOMAIN.mo"
        msgfmt "$po_file" -o "$mo_dir/$DOMAIN.mo"
    done
fi

# 4. Pack into archive
(
    cd "$OUT_DIR"
    zip -r -q "$ZIP_NAME" .
)

echo "Готово: $OUT_DIR/$ZIP_NAME"
