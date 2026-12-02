#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
PLUGIN_DIR="$HOME/.gemini/config/plugins/codex-collab"
SHIM_TARGET="$HOME/.local/bin/codex"

echo "==> Installing Antigravity plugin to $PLUGIN_DIR ..."
mkdir -p "$PLUGIN_DIR/rules" "$PLUGIN_DIR/skills/codex"
cp "$REPO_DIR/plugin.json" "$PLUGIN_DIR/plugin.json"
cp "$REPO_DIR/README.md" "$PLUGIN_DIR/README.md"
cp "$REPO_DIR/rules/AGENTS.md" "$PLUGIN_DIR/rules/AGENTS.md"
cp "$REPO_DIR/skills/codex/SKILL.md" "$PLUGIN_DIR/skills/codex/SKILL.md"

echo "==> Installing codex CLI auto-discovery shim to $SHIM_TARGET ..."
mkdir -p "$HOME/.local/bin"
if [[ ! -e "$SHIM_TARGET" ]] || grep -q "openai.chatgpt-" "$SHIM_TARGET" 2>/dev/null; then
  cp "$REPO_DIR/bin/codex-shim" "$SHIM_TARGET"
  chmod +x "$SHIM_TARGET"
else
  echo "    (Keeping existing $SHIM_TARGET)"
fi

echo "==> Checking Codex CLI availability ..."
if "$SHIM_TARGET" --version >/dev/null 2>&1; then
  echo "    OK: $("$SHIM_TARGET" --version)"
else
  echo "    WARNING: codex binary not found yet."
  echo "    Install Codex CLI via 'npm i -g @openai/codex' or 'brew install --cask codex' (or install the VS Code Codex extension), then run 'codex login'."
fi

echo ""
echo "Done! Start a new Antigravity conversation to use Codex Collab."
echo "You can enable/disable it anytime in Antigravity Customizations -> codex-collab."
