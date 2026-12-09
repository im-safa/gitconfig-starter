#!/usr/bin/env bash
# Structural checks that never write to the user's home directory.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
failures=0

fail() {
  printf 'fail: %s\n' "$1" >&2
  failures=$((failures + 1))
}

ok() {
  printf 'ok: %s\n' "$1"
}

for script in "${ROOT}/install.sh" "${ROOT}/bin/git-doctor.sh" "${ROOT}/tests/validate.sh"; do
  if [ ! -f "$script" ]; then
    continue
  fi
  if bash -n "$script"; then
    ok "syntax ${script#"$ROOT"/}"
  else
    fail "syntax ${script#"$ROOT"/}"
  fi
done

if grep -Eq '^[[:space:]]+rebase = true' "${ROOT}/.gitconfig"; then
  ok "pull.rebase enabled"
else
  fail "pull.rebase missing"
fi

if grep -Eq '^[[:space:]]+ui = auto' "${ROOT}/.gitconfig"; then
  ok "color.ui auto"
else
  fail "color.ui missing"
fi

for include in aliases .gitconfig.local; do
  if grep -Fq "$include" "${ROOT}/.gitconfig"; then
    ok "include ${include}"
  else
    fail "include ${include} missing"
  fi
done

python3 - "${ROOT}/settings.yml" <<'PY'
import sys

path = sys.argv[1]
required = {"backup_existing", "color_ui", "pull_rebase"}
seen = set()
for raw in open(path, encoding="utf-8"):
    line = raw.split("#", 1)[0].strip()
    if not line or ":" not in line:
        continue
    name, _, value = line.partition(":")
    if value.strip():
        seen.add(name.strip())
missing = sorted(required - seen)
if missing:
    print("missing settings: " + ", ".join(missing))
    raise SystemExit(1)
print("ok: settings.yml has all required keys")
PY

if [ "$failures" -ne 0 ]; then
  printf '%d check(s) failed\n' "$failures" >&2
  exit 1
fi
printf 'all checks passed\n'
