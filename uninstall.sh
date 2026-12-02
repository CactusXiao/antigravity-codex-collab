#!/usr/bin/env bash
set -euo pipefail

PLUGIN_DIR="$HOME/.gemini/config/plugins/codex-collab"
rm -rf "$PLUGIN_DIR"
echo "Removed $PLUGIN_DIR"
echo "Note: ~/.local/bin/codex was kept in case you still use it in your shell."
