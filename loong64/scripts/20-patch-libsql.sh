#!/bin/bash
# Make libsql loadable on loong64.
#
# libsql has no loong64 native package. Two upstream assumptions break the
# module before its own "missing native" fallback can run:
#   1. @neon-rs/load's currentTarget() throws "unsupported Linux architecture".
#   2. libsql only falls back to <resources>/libsql/<target>.node, which we do
#      not ship.
# Patch both so the module loads with an empty native binding. Knowledge-base
# and session-attachment RAG then fail gracefully at runtime instead of
# aborting the whole main process.
set -euo pipefail
source "$(dirname "$0")/config.sh"

python3 - "$APP_SRC/release/app/node_modules/libsql" <<'PY'
import os, sys

base = sys.argv[1]
guard_old = "let target = currentTarget();"
guard_new = 'let target; try { target = currentTarget(); } catch { target = "linux-loong64-gnu"; }'

require_old = "  return require(`@libsql/${target}`);\n"
require_new = '''  try {
    return require(`@libsql/${target}`);
  } catch (e) {
    const isMissingTarget =
      e?.code === "MODULE_NOT_FOUND" &&
      typeof e?.message === "string" &&
      (e.message.includes(`@libsql/${target}`) || e.message.includes(`@libsql\\\\${target}`));
    if (!isMissingTarget) throw e;
    const bundledBinary = process.resourcesPath
      ? require("path").join(process.resourcesPath, "libsql", `${target}.node`)
      : null;
    if (bundledBinary && require("fs").existsSync(bundledBinary)) {
      return require(bundledBinary);
    }
    console.error(`[libsql] Native module @libsql/${target} not found`);
    return {};
  }
'''

for name in ("index.js", "promise.js"):
    path = os.path.join(base, name)
    if not os.path.exists(path):
        raise SystemExit(f"missing {path}")
    src = open(path).read()
    if "linux-loong64-gnu" in src:
        print(f"{name}: already patched")
        continue
    if guard_old not in src:
        raise SystemExit(f"{name}: currentTarget guard anchor not found")
    src = src.replace(guard_old, guard_new, 1)
    if require_old in src:
        src = src.replace(require_old, require_new, 1)
    else:
        raise SystemExit(f"{name}: require anchor not found")
    open(path, "w").write(src)
    print(f"{name}: patched")
PY
