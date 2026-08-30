#!/usr/bin/env bash
set -euo pipefail

NAME="levels-framework"
SOURCE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if [[ -z "${HOME:-}" || "$HOME" == "/" ]]; then
  echo "error: HOME must point to a user directory" >&2
  exit 2
fi

DESTINATIONS=(
  "$HOME/.gemini/config/skills/$NAME"
  "$HOME/.gemini/antigravity-cli/skills/$NAME"
)

usage() {
  cat <<'EOF'
Usage: ./install.sh [--uninstall]

Without arguments, installs levels-framework in both native AGY skill roots.
--uninstall removes only those two installed copies.
EOF
}

remove_destination() {
  local destination="$1"
  case "$destination" in
    "$HOME/.gemini/config/skills/$NAME"|"$HOME/.gemini/antigravity-cli/skills/$NAME")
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

case "${1:-}" in
  "")
    validate_source
    for destination in "${DESTINATIONS[@]}"; do
      install_destination "$destination"
      echo "installed $destination"
    done
    ;;
  --uninstall)
    for destination in "${DESTINATIONS[@]}"; do
      remove_destination "$destination"
      echo "removed $destination"
    done
    ;;
  -h|--help)
    usage
    ;;
  *)
    usage >&2
    exit 2
    ;;
esac
