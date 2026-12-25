#!/bin/bash
# CodeBastion loader installer (run as root).
# One run does everything: finds every PHP version (ea-php, alt-php,
# system PHP), downloads the matching loader, test-loads it, enables it
# for CLI and web, restarts PHP-FPM/LiteSpeed PHP, then checks and
# prints a full report.
set -u
BASE="${CODEBASTION_BASE:-https://raw.githubusercontent.com/rafixt/codebastion/main/php/loaders}"
FALLBACK="https://raw.githubusercontent.com/rafixt/codebastion/main/loaders"
ok=0; fail=0; skip=0
declare -a RESULTS=()

echo "==============================================="
echo " CodeBastion Loader Installer"
echo "==============================================="
echo "Server : $(hostname 2>/dev/null || echo unknown)"
echo "Date   : $(date '+%Y-%m-%d %H:%M:%S %Z' 2>/dev/null)"
echo "-----------------------------------------------"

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
  if [ -z "$extdir" ] || [ ! -d "$extdir" ]; then
    echo "SKIP PHP $ver ($phpbin) - no extension dir"
    RESULTS+=("SKIP|PHP $ver|$phpbin|no extension dir"); skip=$((skip+1)); return
  fi
  local tmp; tmp=$(mktemp)
  if ! curl -fsSL "$BASE/codebastion-php${ver}.so" -o "$tmp" 2>/dev/null && ! curl -fsSL "$FALLBACK/codebastion-php${ver}.so" -o "$tmp" 2>/dev/null; then
    echo "SKIP PHP $ver ($phpbin) - no loader build for this version"
    RESULTS+=("SKIP|PHP $ver|$phpbin|no loader build"); skip=$((skip+1)); rm -f "$tmp"; return
  fi
  cp "$tmp" "$extdir/codebastion.so"; chmod 644 "$extdir/codebastion.so"; rm -f "$tmp"
  if ! "$phpbin" -d extension="$extdir/codebastion.so" -m 2>/dev/null | grep -qi '^codebastion$'; then
    rm -f "$extdir/codebastion.so"
    echo "FAIL PHP $ver ($phpbin) - test load failed, rolled back"
    RESULTS+=("FAIL|PHP $ver|$phpbin|test load failed, rolled back"); fail=$((fail+1)); return
  fi
  if [ -n "$inidir" ] && [ "$inidir" != "(none)" ] && [ -d "$inidir" ]; then
    echo "extension=codebastion.so" > "$inidir/99-codebastion.ini"
  fi
  echo "OK   PHP $ver ($phpbin)"
  RESULTS+=("OK|PHP $ver|$phpbin|$extdir/codebastion.so")
  ok=$((ok+1))
}

for p in /opt/cpanel/ea-php*/root/usr/bin/php /opt/alt/php*/usr/bin/php /usr/bin/php /usr/local/bin/php; do
  install_for "$p"
done

# CageFS (CloudLinux): make the new extension visible inside user cages
if command -v cagefsctl >/dev/null 2>&1; then
  cagefsctl --force-update >/dev/null 2>&1
  cagefsctl --remount-all >/dev/null 2>&1
  echo "CageFS updated."
fi

# Restart web PHP so the loader loads in websites, not only CLI
restarted=""
if [ -x /scripts/restartsrv_apache_php_fpm ]; then
  /scripts/restartsrv_apache_php_fpm >/dev/null 2>&1 && restarted="Apache PHP-FPM"
fi
for svc in $(systemctl list-units --type=service --no-legend 2>/dev/null | awk '{print $1}' | grep -E 'php.*-fpm|lshttpd' || true); do
  systemctl restart "$svc" >/dev/null 2>&1 && restarted="${restarted:+$restarted, }$svc"
done
if pgrep -x lsphp >/dev/null 2>&1; then
  pkill lsphp >/dev/null 2>&1 && restarted="${restarted:+$restarted, }LiteSpeed lsphp"
fi
[ -n "$restarted" ] && echo "Web PHP restarted: $restarted"

echo "-----------------------------------------------"
echo " FINAL CHECK"
echo "-----------------------------------------------"
for row in "${RESULTS[@]}"; do
  IFS='|' read -r status ver phpbin detail <<< "$row"
  if [ "$status" = "OK" ]; then
    loaded=$("$phpbin" -r 'echo extension_loaded("codebastion") ? "YES" : "NO";' 2>/dev/null)
    lver=$("$phpbin" -r 'echo function_exists("codebastion_version") ? codebastion_version() : "-";' 2>/dev/null)
    printf " %-4s %-8s loader=%s version=%s\n      %s\n      %s\n" "$status" "$ver" "$loaded" "$lver" "$phpbin" "$detail"
  else
    printf " %-4s %-8s %s\n      %s\n" "$status" "$ver" "$detail" "$phpbin"
  fi
done
echo "-----------------------------------------------"
echo " Installed : $ok"
echo " Failed    : $fail"
echo " Skipped   : $skip (no loader build / no extension dir)"
if [ "$ok" -gt 0 ]; then
  echo " Result    : SUCCESS - CodeBastion loader is active."
  echo " Note      : if a website still says loader missing, that site's"
  echo "             PHP Selector config may override this; check its PHP version."
else
  echo " Result    : FAILED - no PHP version got the loader."
fi
echo "==============================================="
[ "$ok" -gt 0 ]
