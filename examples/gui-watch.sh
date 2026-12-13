#!/usr/bin/env bash
# GUI mode: a human watches while the agent drives the window.
set -euo pipefail
export PATH="$HOME/.dgxo/cariin/bin:$PATH"
cariin-linux &
sleep 2
cariin-cli open https://example.com
cariin-cli snapshot -i
cariin-cli click @p7
