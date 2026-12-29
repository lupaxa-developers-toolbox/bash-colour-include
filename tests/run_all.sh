#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
bash tests/test_version.sh
bash tests/test_bash_colour_include.sh
echo "PASS: all bash-colour-include tests"
