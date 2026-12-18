#!/usr/bin/env bash
# Local gate. The repo has no test suite or linter, so this runs what can be
# checked offline in under a minute:
#   - every .py file compiles
#   - the parser reproduces the tracked parsed_articles.json from source_data/
#   - the API refuses a missing or wrong X-API-Key and reports 503 before startup
# No step calls the model provider: the startup hook (which would embed the
# corpus) never runs, and the keys below are dummies.
# Runs from a fresh clone; creates .venv on first run. Exits non-zero if any check fails.
set -u
cd "$(dirname "$0")/.."

if [ ! -x .venv/bin/python ]; then
  # Production images use Python 3.11; newer interpreters may lack wheels for chromadb.
  PY=""
  for c in python3.11 python3.12 python3; do
    if command -v "$c" >/dev/null 2>&1; then PY="$c"; break; fi
  done
  [ -n "$PY" ] || { echo "check.sh: no python3 found"; exit 1; }
  "$PY" -m venv .venv || exit 1
  .venv/bin/pip install -q --disable-pip-version-check -r requirements.txt || exit 1
fi
PYBIN=.venv/bin/python

failed=()
run() {
  local name="$1"; shift
  echo "==> $name"
  if ! "$@"; then failed+=("$name"); fi
}

run "compileall" "$PYBIN" -m compileall -q -x '/\.venv/' .

run "parser matches parsed_articles.json" "$PYBIN" - <<'PY'
import json, sys
from legal_parser import parse_legal_text
got = parse_legal_text("source_data/TBK_Konut_ve_Catili_Isyeri_Kiralari.txt")
with open("parsed_articles.json", encoding="utf-8") as f:
    want = json.load(f)
if got != want:
    print(f"parsed {len(got)} articles, parsed_articles.json has {len(want)}; contents differ")
    sys.exit(1)
print(f"{len(got)} articles match")
PY

# Dummy keys: load_dotenv() does not override variables that are already set,
# so a local .env is never used here.
run "api auth and readiness" env OPENAI_API_KEY=dummy API_SECRET_KEY=check-key "$PYBIN" - <<'PY'
import sys
from fastapi.testclient import TestClient
import main
c = TestClient(main.app)  # not used as a context manager, so startup does not run
body = {"query_text": "kira"}
cases = [
    ("missing key", {}, 422),
    ("wrong key", {"X-API-Key": "wrong"}, 401),
    ("right key, not started", {"X-API-Key": "check-key"}, 503),
]
bad = 0
for name, headers, want in cases:
    got = c.post("/query", json=body, headers=headers).status_code
    print(f"{name}: {got}")
    if got != want:
        print(f"  expected {want}")
        bad += 1
sys.exit(1 if bad else 0)
PY

echo
if [ ${#failed[@]} -eq 0 ]; then
  echo "check.sh: all checks passed"
  exit 0
fi
echo "check.sh: FAILED: ${failed[*]}"
exit 1
