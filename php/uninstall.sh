#!/bin/bash
# CodeBastion loader uninstaller (run as root).
# Removes codebastion.so and 99-codebastion.ini from every PHP version.
set -u
removed=0
uninstall_for() {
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
  local did=0
  if [ -n "$extdir" ] && [ -f "$extdir/codebastion.so" ]; then
    rm -f "$extdir/codebastion.so"; did=1
  fi
  if [ -n "$inidir" ] && [ "$inidir" != "(none)" ] && [ -f "$inidir/99-codebastion.ini" ]; then
    rm -f "$inidir/99-codebastion.ini"; did=1
  fi
  if [ "$did" = 1 ]; then
    echo "REMOVED PHP $ver ($phpbin)"; removed=$((removed+1))
  fi
}
for p in /opt/cpanel/ea-php*/root/usr/bin/php /opt/alt/php*/usr/bin/php /usr/bin/php /usr/local/bin/php; do
  uninstall_for "$p"
done
command -v cagefsctl >/dev/null && cagefsctl --force-update >/dev/null 2>&1 && cagefsctl --remount-all >/dev/null 2>&1
echo "CodeBastion removed from $removed PHP version(s)."
if [ -x /scripts/restartsrv_apache_php_fpm ]; then
  /scripts/restartsrv_apache_php_fpm >/dev/null 2>&1 && echo "PHP-FPM restarted."
else
  echo "Restart Apache / LiteSpeed / PHP-FPM to finish."
fi
