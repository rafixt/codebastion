#!/bin/bash
# CodeBastion loader installer (run as root).
# Installs BOTH loaders: PHP (every ea-php/alt-php/system PHP found) and Python (python3).
set -u
BASE="${CODEBASTION_BASE:-https://raw.githubusercontent.com/rafixt/codebastion/main/php/loaders}"
FALLBACK="https://raw.githubusercontent.com/rafixt/codebastion/main/loaders"
fail=0; ok=0
install_for() {
  local phpbin="$1"
  [ -x "$phpbin" ] || return
  local ver extdir inidir
  ver=$("$phpbin" -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;' 2>/dev/null) || return
  extdir=$("$phpbin" -r 'echo ini_get("extension_dir");' 2>/dev/null)
  inidir=$("$phpbin" --ini 2>/dev/null | awk -F': ' '/Scan for additional/{print $2}')
  # Web server scan dir can differ from CLI (EasyApache/CloudLinux):
  case "$phpbin" in
    /opt/cpanel/ea-php*/root/usr/bin/php)
      inidir="$(echo "$phpbin" | sed 's|/usr/bin/php$|/etc/php.d|')" ;;
    /opt/alt/php*/usr/bin/php)
      inidir="$(echo "$phpbin" | sed 's|/usr/bin/php$|/etc/php.d|')" ;;
  esac
  [ -n "$extdir" ] && [ -d "$extdir" ] || { echo "SKIP $phpbin (no extension dir)"; return; }
  local tmp; tmp=$(mktemp)
  if ! curl -fsSL "$BASE/codebastion-php${ver}.so" -o "$tmp" 2>/dev/null && ! curl -fsSL "$FALLBACK/codebastion-php${ver}.so" -o "$tmp"; then
    echo "SKIP PHP $ver (no loader build)"; rm -f "$tmp"; return
  fi
  cp "$tmp" "$extdir/codebastion.so"; chmod 644 "$extdir/codebastion.so"; rm -f "$tmp"
  if ! "$phpbin" -d extension="$extdir/codebastion.so" -m 2>/dev/null | grep -qi '^codebastion$'; then
    rm -f "$extdir/codebastion.so"
    echo "FAIL PHP $ver (test load failed, rolled back)"; fail=$((fail+1)); return
  fi
  if [ -n "$inidir" ] && [ "$inidir" != "(none)" ] && [ -d "$inidir" ]; then
    echo "extension=codebastion.so" > "$inidir/99-codebastion.ini"
  fi
  echo "OK   PHP $ver ($phpbin)"; ok=$((ok+1))
}
for p in /opt/cpanel/ea-php*/root/usr/bin/php /opt/alt/php*/usr/bin/php /usr/bin/php /usr/local/bin/php; do
  install_for "$p"
done
command -v cagefsctl >/dev/null && cagefsctl --force-update >/dev/null 2>&1 && cagefsctl --remount-all >/dev/null 2>&1
echo "CodeBastion enabled for $ok PHP version(s)."
# Python loader (best effort: skipped if python3 or a matching build is missing)
if command -v python3 >/dev/null; then
  echo "Installing CodeBastion Python loader..."
  curl -fsSL https://raw.githubusercontent.com/rafixt/codebastion/main/python/install.sh | bash || echo "SKIP Python loader (no build for this Python version yet)"
else
  echo "SKIP Python loader (python3 not found)"
fi
[ "$ok" -gt 0 ]
