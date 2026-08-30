#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TEST_HOME="$(mktemp -d "${TMPDIR:-/tmp}/levels-framework-test.XXXXXX")"
trap 'rm -rf -- "$TEST_HOME"' EXIT

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

assert_file() {
  [[ -f "$1" ]] || fail "missing file: $1"
}

assert_absent() {
  [[ ! -e "$1" ]] || fail "unexpected path: $1"
}

[[ "$(<"$ROOT/VERSION")" == "1.2.0" ]] || fail "VERSION is not 1.2.0"
grep -q '^# Levels Framework (LEVELS) v1\.2\.0$' "$ROOT/SKILL.md" || fail "SKILL.md heading version mismatch"
grep -q 'LEVELS framework (v1\.2\.0)' "$ROOT/SKILL.md" || fail "SKILL.md prompt version mismatch"
grep -q '^# levels-framework v1\.2\.0 — Installation$' "$ROOT/INSTALL.md" || fail "INSTALL.md version mismatch"
grep -q 'v1\.2\.0 compatible' "$ROOT/references/examples-and-antipatterns.md" || fail "examples version mismatch"
grep -q 'v1\.2\.0 compatible' "$ROOT/references/scoring-details.md" || fail "scoring version mismatch"
grep -q '^name: levels-framework$' "$ROOT/SKILL.md" || fail "skill name missing"
grep -q '^description: ' "$ROOT/SKILL.md" || fail "skill description missing"

HOME="$TEST_HOME" "$ROOT/install.sh"

DESTINATIONS=(
  "$TEST_HOME/.gemini/config/skills/levels-framework"
  "$TEST_HOME/.gemini/antigravity-cli/skills/levels-framework"
)

for destination in "${DESTINATIONS[@]}"; do
  assert_file "$destination/SKILL.md"
  assert_file "$destination/INSTALL.md"
  assert_file "$destination/VERSION"
  assert_file "$destination/install.sh"
  assert_file "$destination/references/examples-and-antipatterns.md"
  assert_file "$destination/references/scoring-details.md"
  cmp -s "$ROOT/SKILL.md" "$destination/SKILL.md" || fail "SKILL.md copy mismatch: $destination"
  cmp -s "$ROOT/VERSION" "$destination/VERSION" || fail "VERSION copy mismatch: $destination"
done

assert_absent "$TEST_HOME/.agy"

touch "${DESTINATIONS[0]}/stale-file"
HOME="$TEST_HOME" "$ROOT/install.sh"
assert_absent "${DESTINATIONS[0]}/stale-file"

HOME="$TEST_HOME" "${DESTINATIONS[0]}/install.sh" --uninstall
for destination in "${DESTINATIONS[@]}"; do
  assert_absent "$destination"
done

echo "PASS: levels-framework package and AGY installer"
