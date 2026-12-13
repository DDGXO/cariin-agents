#!/usr/bin/env bash
# Search, follow the first result by ref, print its text.
set -euo pipefail
export PATH="$HOME/.dgxo/cariin/bin:$PATH"
cariin-cli --headless search rust programming
cariin-cli --headless snapshot -i
# Replace @p8 with the ref of the result you want.
cariin-cli --headless click @p8
cariin-cli --headless text
cariin-cli --headless kill
