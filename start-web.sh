#!/usr/bin/env bash
#
# Serve the LingGaling web build locally.
# Linux/macOS counterpart of the Windows "Start LingGaling.bat" launcher.
#
# Usage:
#   ./start-web.sh                  serve the default directory (see below)
#   ./start-web.sh <directory>      serve a specific directory
#   ./start-web.sh <directory> <port>
#
# The directory defaults to app/build/web (after `cd app && flutter build
# web`), or ./web if you extracted LingGaling-Web.zip next to this script.
# The port defaults to 8080. The server binds to 127.0.0.1 only.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

die() {
  printf 'error: %s\n' "$1" >&2
  exit 1
}

if [ "$#" -ge 1 ]; then
  dir="$1"
else
  if [ -f "${SCRIPT_DIR}/app/build/web/index.html" ]; then
    dir="${SCRIPT_DIR}/app/build/web"
  elif [ -f "${SCRIPT_DIR}/web/index.html" ]; then
    dir="${SCRIPT_DIR}/web"
  else
    die "no web build found. Either:
  cd app && flutter build web          # then re-run this script
  unzip dist/LingGaling-Web.zip        # creates web/ (or LingGaling-Web/)"
  fi
fi

port="${2:-8080}"

[ -d "${dir}" ] || die "directory not found: ${dir}"
[ -f "${dir}/index.html" ] ||
  die "no index.html in '${dir}' - is that the Flutter web build output?"

command -v python3 >/dev/null 2>&1 ||
  die "python3 not found on PATH. Install Python 3 (e.g. sudo dnf install python3 / sudo apt install python3)"

printf 'Serving %s at http://localhost:%s/ (Ctrl+C to stop)\n' "${dir}" "${port}"
exec python3 -m http.server "${port}" --bind 127.0.0.1 --directory "${dir}"
