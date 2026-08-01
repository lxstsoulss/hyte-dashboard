#!/usr/bin/env bash
set -e

DEST="${XDG_CONFIG_HOME:-$HOME/.config}/DankMaterialShell/plugins/HyteDashboard"
SRC="$(cd "$(dirname "$0")" && pwd)/plugin"

if [ ! -f "$SRC/plugin.json" ]; then
    echo "error: plugin/ not found next to this script" >&2
    exit 1
fi

mkdir -p "$DEST"
cp "$SRC/HyteDashboard.qml" "$SRC/plugin.json" "$DEST/"

echo "Installed to $DEST"
echo
echo "Next: register a desktop widget instance, then restart DMS:"
echo "  systemctl --user restart dms.service"
echo
echo "See the README for the settings.json snippet."
