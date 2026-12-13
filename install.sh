#!/usr/bin/env bash
# Cariin Agents installer.
#
# Everything lands in one place, nothing scattered:
#
#   ~/.dgxo/cariin/
#     bin/cariin-cli
#     bin/cariin-linux
#     skills/cariin-agents/SKILL.md
#     assets/logo.png
#     examples/
#     README.md  AGENTS.md  llms.txt  mcp.json  LICENSE  CHANGELOG.md
#
# Set GH_TOKEN if the release repositories are private in your environment.
# Set CARIIN_HOME to override the install root (default ~/.dgxo/cariin).
set -euo pipefail

CARIIN_HOME="${CARIIN_HOME:-$HOME/.dgxo/cariin}"
BIN_DIR="$CARIIN_HOME/bin"

# Create ~/.dgxo first when it does not exist yet, then the whole tree.
mkdir -p "$HOME/.dgxo"
mkdir -p "$BIN_DIR" \
  "$CARIIN_HOME/skills/cariin-agents" \
  "$CARIIN_HOME/assets" \
  "$CARIIN_HOME/examples"

auth=()
if [ -n "${GH_TOKEN:-}" ]; then
  auth=(-H "Authorization: Bearer ${GH_TOKEN}")
fi

fetch_release_asset() {
  repo="$1"
  asset="$2"
  dest="$3"
  api="https://api.github.com/repos/${repo}/releases/latest"
  url="$(curl -fsSL "${auth[@]}" -H "Accept: application/vnd.github+json" "$api" \
    | grep -o '"browser_download_url": *"[^"]*'"$asset"'"' \
    | head -n 1 | cut -d '"' -f 4)"
  if [ -z "$url" ] && [ -n "${GH_TOKEN:-}" ]; then
    # Private repository: resolve the asset id and download through the API.
    id="$(curl -fsSL "${auth[@]}" -H "Accept: application/vnd.github+json" "$api" \
      | grep -B 20 '"name": *"'"$asset"'"' | grep -o '"id": *[0-9]*' | tail -n 1 | grep -o '[0-9]*')"
    curl -fsSL "${auth[@]}" -H "Accept: application/octet-stream" \
      "https://api.github.com/repos/${repo}/releases/assets/${id}" -o "$dest"
  else
    curl -fsSL "${auth[@]}" "$url" -o "$dest"
  fi
  chmod +x "$dest"
  echo "installed $dest"
}

fetch_release_asset "DDGXO/cariin-cli" "cariin-cli-linux-x86_64" "$BIN_DIR/cariin-cli"
fetch_release_asset "DDGXO/cariin-linux" "cariin-linux-x86_64" "$BIN_DIR/cariin-linux"

# Skills, assets, examples, and docs: copy from this checkout when the
# installer runs inside one, otherwise fetch them from the repository.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || echo "")"
RAW_BASE="https://raw.githubusercontent.com/DDGXO/cariin-agents/main"

install_file() {
  rel="$1"
  dest="$CARIIN_HOME/$rel"
  mkdir -p "$(dirname "$dest")"
  if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/$rel" ]; then
    cp "$SCRIPT_DIR/$rel" "$dest"
  else
    curl -fsSL "${auth[@]}" "$RAW_BASE/$rel" -o "$dest"
  fi
  echo "installed $dest"
}

install_file "skills/cariin-agents/SKILL.md"
install_file "assets/logo.png"
install_file "examples/headless-read.sh"
install_file "examples/search-and-click.sh"
install_file "examples/form-session.sh"
install_file "examples/gui-watch.sh"
install_file "README.md"
install_file "AGENTS.md"
install_file "llms.txt"
install_file "mcp.json"
install_file "LICENSE"
install_file "CHANGELOG.md"
chmod +x "$CARIIN_HOME/examples/"*.sh

echo
echo "Cariin Agents installed in $CARIIN_HOME"
case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *)
    echo "To run cariin-cli and cariin-linux by name, add this to your shell config:"
    echo "  export PATH=\"$BIN_DIR:\$PATH\""
    ;;
esac

"$BIN_DIR/cariin-cli" doctor
