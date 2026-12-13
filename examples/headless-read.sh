#!/usr/bin/env bash
# Read a page headless, then clean up.
set -euo pipefail
export PATH="$HOME/.dgxo/cariin/bin:$PATH"
cariin-cli --headless open https://example.com
cariin-cli --headless page
cariin-cli --headless read https://example.com
cariin-cli --headless kill
