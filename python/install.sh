#!/bin/bash
# CodeBastion Python loader installer.
# Copies the loader matching your Python version into site-packages.
set -eu
PY="${PYTHON:-python3}"
VER=$("$PY" -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')
SITE=$("$PY" -c 'import site; print(site.getsitepackages()[0])')
DIR="$(cd "$(dirname "$0")" 2>/dev/null && pwd || echo .)"
SO=$(ls "$DIR"/loaders/codebastion_py.cpython-"${VER//./}"*.so 2>/dev/null | head -1 || true)
if [ -z "$SO" ]; then
  # Remote mode (curl | bash): download matching build from GitHub
  ARCH=$(uname -m)
  NAME="codebastion_py.cpython-${VER//./}-${ARCH}-linux-gnu.so"
  TMP=$(mktemp -d)
  if curl -fsSL "https://raw.githubusercontent.com/rafixt/codebastion/main/python/loaders/$NAME" -o "$TMP/$NAME"; then
    SO="$TMP/$NAME"
  else
    echo "No CodeBastion loader build for Python $VER ($ARCH) yet."
    echo "Available builds: https://github.com/rafixt/codebastion/tree/main/python/loaders"
    exit 1
  fi
fi
mkdir -p "$SITE"
cp "$SO" "$SITE/"
"$PY" -c 'import codebastion_py; print("CodeBastion Python loader", codebastion_py.version(), "installed")'
