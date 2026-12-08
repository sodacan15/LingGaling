#!/usr/bin/env bash
#
# Build, install or uninstall the standalone LingGaling CLI for Linux.
#
# Usage:
#   tool/build_cli_linux.sh                 build dist/LingGaling (default)
#   tool/build_cli_linux.sh build            same as above
#   tool/build_cli_linux.sh install          build, then copy to ~/.local/bin
#   tool/build_cli_linux.sh uninstall        remove ~/.local/bin/LingGaling
#   tool/build_cli_linux.sh help             show this help
#
# The executable is fully self-contained: the word bank is compiled in
# (engine/bin/seed_data.g.dart, generated from db/*.sql), so no Dart/Flutter
# SDK, database file or working-directory assumptions are needed at runtime.
# Output name matches the Windows CLI convention: dist/LingGaling (no .exe).

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
ENGINE_DIR="${REPO_ROOT}/engine"
ENTRY="bin/linggaling.dart"
OUT="${REPO_ROOT}/dist/LingGaling"
INSTALL_DIR="${LINGGALING_INSTALL_DIR:-${HOME}/.local/bin}"

usage() {
  sed -n '3,15p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

die() {
  printf 'error: %s\n' "$1" >&2
  exit 1
}

require_dart() {
  command -v dart >/dev/null 2>&1 ||
    die "dart not found on PATH. Install the Dart SDK (or Flutter, which bundles it) first - see scripts/setup.sh"
}

do_build() {
  require_dart
  [ -f "${ENGINE_DIR}/${ENTRY}" ] ||
    die "entry point not found: ${ENGINE_DIR}/${ENTRY}"
  [ -f "${ENGINE_DIR}/bin/seed_data.g.dart" ] ||
    die "bin/seed_data.g.dart is missing. From engine/ run: dart run tool/generate_seed.dart"
  mkdir -p "${REPO_ROOT}/dist"
  printf 'Building %s ...\n' "${OUT}"
  (cd "${ENGINE_DIR}" && dart compile exe "${ENTRY}" -o "${OUT}")
  chmod 0755 "${OUT}"
  printf 'Built %s\n' "${OUT}"
}

do_install() {
  do_build
  mkdir -p "${INSTALL_DIR}"
  install -m 0755 "${OUT}" "${INSTALL_DIR}/LingGaling"
  printf 'Installed %s\n' "${INSTALL_DIR}/LingGaling"
  case ":${PATH}:" in
    *":${INSTALL_DIR}:"*)
      printf 'Run it from anywhere with: LingGaling "<ilocano text>"\n'
      ;;
    *)
      printf 'note: %s is not on your PATH. Add it with:\n' "${INSTALL_DIR}"
      printf '  export PATH="%s:$PATH"\n' "${INSTALL_DIR}"
      printf 'then run: LingGaling "<ilocano text>"\n'
      ;;
  esac
}

do_uninstall() {
  if [ -f "${INSTALL_DIR}/LingGaling" ]; then
    rm -f "${INSTALL_DIR}/LingGaling"
    printf 'Removed %s\n' "${INSTALL_DIR}/LingGaling"
  else
    printf 'Nothing to remove: %s not found\n' "${INSTALL_DIR}/LingGaling"
  fi
}

command="${1:-build}"

case "${command}" in
  build)
    do_build
    ;;
  install)
    do_install
    ;;
  uninstall)
    do_uninstall
    ;;
  help|-h|--help)
    usage
    ;;
  *)
    die "unknown command '${command}' (expected: build, install, uninstall, help)"
    ;;
esac
