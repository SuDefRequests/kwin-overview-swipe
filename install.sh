#!/usr/bin/env bash
# Install the 4-finger Overview gesture config. Safe to re-run.
set -euo pipefail

CONFIG_DIR="$HOME/.config/inputactions"
CONFIG_FILE="$CONFIG_DIR/config.yaml"
SOURCE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/config.yaml"

if [[ ! -f "$SOURCE" ]]; then
    echo "error: config.yaml not found next to install.sh" >&2
    exit 1
fi

for tool in inputactions kwriteconfig6 qdbus-qt6; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "error: required tool not found: $tool" >&2
        exit 1
    fi
done

mkdir -p "$CONFIG_DIR"

if [[ -f "$CONFIG_FILE" ]]; then
    backup="$CONFIG_FILE.bak.$(date +%Y%m%d%H%M%S)"
    cp -- "$CONFIG_FILE" "$backup"
    echo "Backed up existing config to $backup"
fi

cp -- "$SOURCE" "$CONFIG_FILE"
echo "Installed $CONFIG_FILE"

kwriteconfig6 --file kwinrc --group Plugins --key kwin_gesturesEnabled true
echo "Enabled the InputActions KWin plugin (kwin_gestures)"

qdbus-qt6 org.kde.KWin /KWin org.kde.KWin.reconfigure >/dev/null 2>&1 || true
inputactions config reload

echo "Validating config..."
if output="$(inputactions config issues 2>&1)" && [[ -z "$output" ]]; then
    echo "OK - no config issues."
else
    echo "warning: config issues reported:" >&2
    echo "$output" >&2
fi

echo "Done. Swipe up with 4 fingers to open Overview."
