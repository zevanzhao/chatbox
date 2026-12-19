#!/bin/bash
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
bash "$HERE/scripts/00-fetch.sh"
bash "$HERE/scripts/10-install-deps.sh"
bash "$HERE/scripts/15-build-libsql.sh"
bash "$HERE/scripts/20-patch-libsql.sh"
bash "$HERE/scripts/16-build-sherpa.sh"
bash "$HERE/scripts/30-build.sh"
bash "$HERE/scripts/40-assemble.sh"
bash "$HERE/scripts/50-package.sh"
