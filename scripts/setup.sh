#!/usr/bin/env bash
#
# LingGaling setup checker for Linux (and macOS).
#
# Usage:
#   scripts/setup.sh            check prerequisites, fetch packages, run tests
#   scripts/setup.sh --check    only print the prerequisite report
#
# Nothing is ever installed: missing packages are reported together with the
# exact commands to run for Fedora (dnf) and Ubuntu/Debian (apt).

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

CHECK_ONLY=0
case "${1:-}" in
  "" ) ;;
  --check ) CHECK_ONLY=1 ;;
  -h|--help ) sed -n '3,10p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
  * ) printf 'error: unknown option %s (try --check or --help)\n' "$1" >&2; exit 1 ;;
esac

ok()   { printf '  [ ok ] %s\n' "$1"; }
miss() { printf '  [MISS] %s\n' "$1"; MISSING+=("$1"); }

have() { command -v "$1" >/dev/null 2>&1; }

printf 'LingGaling setup check\n'
printf '======================\n\n'

MISSING=()
DESKTOP_MISSING=()

# --- Core tools (required for engine + app + tests) -------------------------

if have git; then ok "git: $(git --version | awk '{print $3}')"; else miss "git"; fi

DART=""
if have dart; then
  DART="dart"
elif have flutter; then
  flutter_dir="$(dirname "$(readlink -f "$(command -v flutter)")")"
  [ -x "${flutter_dir}/dart" ] && DART="${flutter_dir}/dart"
fi

if [ -n "${DART}" ]; then
  dart_ver="$("${DART}" --version 2>&1 | head -1)"
  ok "dart: ${dart_ver}"
  case "${dart_ver}" in
    *"version: 3."*|*"version: 4."* ) ;;
    * ) printf '         warning: engine requires Dart SDK >=3.0.0 <4.0.0\n' ;;
  esac
else
  miss "dart (Dart SDK >=3.0.0; bundled with Flutter)"
fi

if have flutter; then
  ok "flutter: $(flutter --version 2>/dev/null | head -1)"
else
  miss "flutter (https://docs.flutter.dev/get-started/install)"
fi

# --- Optional: local web launcher -------------------------------------------

if have python3; then ok "python3: $(python3 --version 2>&1)"; else miss "python3 (needed by start-web.sh)"; fi

# --- Optional: Linux desktop toolchain (flutter build linux) ----------------
# Prerequisite list follows https://docs.flutter.dev/platform-integration/linux/setup

if [ "$(uname -s)" = "Linux" ]; then
  for tool in clang cmake ninja pkg-config; do
    if have "${tool}"; then
      ok "${tool}"
    else
      miss "${tool}"
      DESKTOP_MISSING+=("${tool}")
    fi
  done

  if have pkg-config && pkg-config --exists gtk+-3.0 2>/dev/null; then
    ok "GTK 3 development headers (gtk+-3.0 $(pkg-config --modversion gtk+-3.0))"
  else
    miss "GTK 3 development headers (gtk+-3.0)"
    DESKTOP_MISSING+=("gtk3")
  fi

  # sqflite_common_ffi loads the system SQLite library on desktop.
  if ldconfig -p 2>/dev/null | grep -q 'libsqlite3\.so'; then
    ok "system SQLite (libsqlite3.so)"
  elif [ -e /usr/lib/libsqlite3.so.0 ] || [ -e /usr/lib64/libsqlite3.so.0 ] ||
       [ -e /lib/x86_64-linux-gnu/libsqlite3.so.0 ]; then
    ok "system SQLite (libsqlite3.so.0)"
  else
    miss "system SQLite (libsqlite3.so.0)"
    DESKTOP_MISSING+=("sqlite")
  fi
fi

# --- Report ------------------------------------------------------------------

if [ "${#MISSING[@]}" -gt 0 ]; then
  printf '\nMissing: %s\n' "${MISSING[*]}"

  if [ "${#DESKTOP_MISSING[@]}" -gt 0 ]; then
    printf '\nDesktop toolchain for "flutter build linux" - run the command for your distro:\n'
    printf '  Fedora:\n'
    printf '    sudo dnf install clang cmake ninja-build pkgconf-pkg-config gtk3-devel gcc-c++ sqlite-libs python3\n'
    printf '  Ubuntu / Debian:\n'
    printf '    sudo apt-get install -y clang cmake ninja-build pkg-config libgtk-3-dev libstdc++-12-dev libsqlite3-0 python3\n'
    printf '  (packages listed per https://docs.flutter.dev/platform-integration/linux/setup)\n'
  fi

  # git / dart / flutter cannot be worked around from here.
  if ! have git || [ -z "${DART}" ] || ! have flutter; then
    printf '\nInstall the missing core tools above, then re-run scripts/setup.sh.\n'
    printf 'Flutter itself: https://docs.flutter.dev/get-started/install\n'
    exit 1
  fi
else
  printf '\nAll prerequisites found.\n'
fi

if [ "${CHECK_ONLY}" = "1" ]; then
  exit 0
fi

# --- Dependencies -----------------------------------------------------------

printf '\n==> dart pub get (engine)\n'
(cd "${REPO_ROOT}/engine" && "${DART}" pub get)

printf '\n==> flutter pub get (app)\n'
(cd "${REPO_ROOT}/app" && flutter pub get)

# --- Tests -------------------------------------------------------------------

printf '\n==> engine tests\n'
(cd "${REPO_ROOT}/engine" && "${DART}" test)

printf '\n==> app tests\n'
(cd "${REPO_ROOT}/app" && flutter test)

printf '\nSetup complete. Next steps:\n'
printf '  CLI:     tool/build_cli_linux.sh install     # dist/LingGaling -> ~/.local/bin\n'
printf '  Desktop: cd app && flutter run -d linux      # needs the desktop toolchain above\n'
printf '  Web:     ./start-web.sh                       # after cd app && flutter build web\n'
