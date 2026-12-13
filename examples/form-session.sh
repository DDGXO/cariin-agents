#!/usr/bin/env bash
# Isolated session, fill a form, save state for reuse.
set -euo pipefail
export PATH="$HOME/.dgxo/cariin/bin:$PATH"
cariin-cli --headless --session work open https://example.com/login
cariin-cli --headless --session work snapshot -i
cariin-cli --headless --session work fill @p4 "user@example.com"
cariin-cli --headless --session work submit
cariin-cli --headless --session work assert text Welcome
cariin-cli --headless --session work state save work-state.json
cariin-cli --headless --session work kill
