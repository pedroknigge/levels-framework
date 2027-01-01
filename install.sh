#!/usr/bin/env bash
set -euo pipefail

NAME="levels-framework"
SOURCE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if [[ -z "${HOME:-}" || "$HOME" == "/" ]]; then
  echo "error: HOME must point to a user directory" >&2
  exit 2
fi

AGY_DESTINATIONS=(
  "$HOME/.gemini/config/skills/$NAME"
  "$HOME/.gemini/antigravity-cli/skills/$NAME"
)
FX_DESTINATION="$HOME/.fx/skills/$NAME"

usage() {
  cat <<'EOF'
Usage: ./install.sh [--fx] [--uninstall]

Without arguments, installs levels-framework in both native AGY skill roots.
When fx is on PATH or ~/.fx exists, also copies the skill to ~/.fx/skills/levels-framework.
--fx forces that fx copy even when fx is not detected.
--uninstall removes only the allowlisted installed copies.
EOF
}

remove_destination() {
  local destination="$1"
  case "$destination" in
    "$HOME/.gemini/config/skills/$NAME"|"$HOME/.gemini/antigravity-cli/skills/$NAME"|"$HOME/.fx/skills/$NAME")
      rm -rf -- "$destination"
      ;;
    *)
      echo "error: refusing unexpected destination: $destination" >&2
      exit 2
      ;;
  esac
}

install_destination() {
  local destination="$1"
  remove_destination "$destination"
  mkdir -p -- "$destination/references"
  cp -- "$SOURCE_DIR/SKILL.md" "$destination/SKILL.md"
  cp -- "$SOURCE_DIR/INSTALL.md" "$destination/INSTALL.md"
  cp -- "$SOURCE_DIR/VERSION" "$destination/VERSION"
  cp -- "$SOURCE_DIR/install.sh" "$destination/install.sh"
  cp -- "$SOURCE_DIR/references/examples-and-antipatterns.md" "$destination/references/examples-and-antipatterns.md"
  cp -- "$SOURCE_DIR/references/scoring-details.md" "$destination/references/scoring-details.md"
}

validate_source() {
  local source_file
  local required_files=(
    "SKILL.md"
    "INSTALL.md"
    "VERSION"
    "install.sh"
    "references/examples-and-antipatterns.md"
    "references/scoring-details.md"
  )
  for source_file in "${required_files[@]}"; do
    if [[ ! -f "$SOURCE_DIR/$source_file" ]]; then
      echo "error: missing package file: $source_file" >&2
      exit 2
    fi
  done
}

fx_detected() {
  command -v fx >/dev/null 2>&1 || [[ -d "$HOME/.fx" ]]
}

FORCE_FX=0
UNINSTALL=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --fx)
      FORCE_FX=1
      shift
      ;;
    --uninstall)
      UNINSTALL=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      usage >&2
      exit 2
      ;;
  esac
done

if [[ "$UNINSTALL" -eq 1 ]]; then
  for destination in "${AGY_DESTINATIONS[@]}" "$FX_DESTINATION"; do
    remove_destination "$destination"
    echo "removed $destination"
  done
  exit 0
fi

validate_source
for destination in "${AGY_DESTINATIONS[@]}"; do
  install_destination "$destination"
  echo "installed $destination"
done

if [[ "$FORCE_FX" -eq 1 ]] || fx_detected; then
  install_destination "$FX_DESTINATION"
  echo "installed $FX_DESTINATION"
fi
