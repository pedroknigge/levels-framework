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

assert_real_dir() {
  [[ -d "$1" && ! -L "$1" ]] || fail "expected real directory: $1"
}

assert_skill_copy() {
  local destination="$1"
  assert_real_dir "$destination"
  assert_file "$destination/SKILL.md"
  assert_file "$destination/INSTALL.md"
  assert_file "$destination/VERSION"
  assert_file "$destination/install.sh"
  assert_file "$destination/references/examples-and-antipatterns.md"
  assert_file "$destination/references/scoring-details.md"
  [[ ! -L "$destination/SKILL.md" ]] || fail "SKILL.md must be a real copy: $destination"
  cmp -s "$ROOT/SKILL.md" "$destination/SKILL.md" || fail "SKILL.md copy mismatch: $destination"
  cmp -s "$ROOT/VERSION" "$destination/VERSION" || fail "VERSION copy mismatch: $destination"
}

# Keep detection independent of a host fx install.
SAFE_PATH="/usr/bin:/bin"
FX_DEST="$TEST_HOME/.fx/skills/levels-framework"

[[ "$(<"$ROOT/VERSION")" == "1.2.0" ]] || fail "VERSION is not 1.2.0"
grep -q '^# Levels Framework (LEVELS) v1\.2\.0$' "$ROOT/SKILL.md" || fail "SKILL.md heading version mismatch"
grep -q 'LEVELS framework (v1\.2\.0)' "$ROOT/SKILL.md" || fail "SKILL.md prompt version mismatch"
grep -q '^# levels-framework v1\.2\.0 — Installation$' "$ROOT/INSTALL.md" || fail "INSTALL.md version mismatch"
grep -q 'v1\.2\.0 compatible' "$ROOT/references/examples-and-antipatterns.md" || fail "examples version mismatch"
grep -q 'v1\.2\.0 compatible' "$ROOT/references/scoring-details.md" || fail "scoring version mismatch"
grep -q '^name: levels-framework$' "$ROOT/SKILL.md" || fail "skill name missing"
grep -q '^description: ' "$ROOT/SKILL.md" || fail "skill description missing"
grep -q 'Agent install prompt' "$ROOT/INSTALL.md" || fail "INSTALL.md missing agent install prompt"
grep -q '\$levels-framework' "$ROOT/INSTALL.md" || fail "INSTALL.md missing fx invocation"

PATH="$SAFE_PATH" HOME="$TEST_HOME" "$ROOT/install.sh"

DESTINATIONS=(
  "$TEST_HOME/.gemini/config/skills/levels-framework"
  "$TEST_HOME/.gemini/antigravity-cli/skills/levels-framework"
)

for destination in "${DESTINATIONS[@]}"; do
  assert_skill_copy "$destination"
done

assert_absent "$TEST_HOME/.agy"
assert_absent "$FX_DEST"
assert_absent "$TEST_HOME/.fx"

touch "${DESTINATIONS[0]}/stale-file"
PATH="$SAFE_PATH" HOME="$TEST_HOME" "$ROOT/install.sh"
assert_absent "${DESTINATIONS[0]}/stale-file"
assert_absent "$FX_DEST"

mkdir -p "$TEST_HOME/.fx"
PATH="$SAFE_PATH" HOME="$TEST_HOME" "$ROOT/install.sh"
assert_skill_copy "$FX_DEST"
touch "$FX_DEST/stale-file"
PATH="$SAFE_PATH" HOME="$TEST_HOME" "$ROOT/install.sh"
assert_absent "$FX_DEST/stale-file"
assert_skill_copy "$FX_DEST"

PATH="$SAFE_PATH" HOME="$TEST_HOME" "${DESTINATIONS[0]}/install.sh" --uninstall
for destination in "${DESTINATIONS[@]}"; do
  assert_absent "$destination"
done
assert_absent "$FX_DEST"

PATH="$SAFE_PATH" HOME="$TEST_HOME" "$ROOT/install.sh" --fx
assert_skill_copy "$FX_DEST"
for destination in "${DESTINATIONS[@]}"; do
  assert_skill_copy "$destination"
done

PATH="$SAFE_PATH" HOME="$TEST_HOME" "$ROOT/install.sh" --uninstall
assert_absent "$FX_DEST"
for destination in "${DESTINATIONS[@]}"; do
  assert_absent "$destination"
done

rm -rf -- "$TEST_HOME/.fx"
FAKE_BIN="$TEST_HOME/fake-bin"
mkdir -p -- "$FAKE_BIN"
printf '#!/bin/sh\nexit 0\n' > "$FAKE_BIN/fx"
chmod +x "$FAKE_BIN/fx"
PATH="$FAKE_BIN:$SAFE_PATH" HOME="$TEST_HOME" "$ROOT/install.sh"
assert_skill_copy "$FX_DEST"

PATH="$FAKE_BIN:$SAFE_PATH" HOME="$TEST_HOME" "$ROOT/install.sh" --uninstall
assert_absent "$FX_DEST"

echo "PASS: levels-framework package, AGY installer, and fx installer"
