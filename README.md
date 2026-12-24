# CodeBastion Loader

Run CodeBastion-protected PHP files on any cPanel, CloudLinux or VPS server —
installed for every PHP version with a single command.

CodeBastion is a code-protection system for PHP developers who sell or
distribute commercial PHP software. Protected files run normally, but their
source code is not readable. This repository provides the free **loader
extension**; the encoder is private.

## Install (one command, as root)

```bash
curl -fsSL https://raw.githubusercontent.com/rafixt/codebastion/main/install.sh | sudo bash
```

The installer detects EasyApache (ea-php), CloudLinux (alt-php) and system
PHP, test-loads each build before enabling it, and rolls back on failure.

## Verify

```bash
php -m | grep -i codebastion
php -r "echo codebastion_version();"
```

## Protected files

Protected files are binary. Upload them as binary — never open or edit them
in a text editor, or the loader will refuse to run them with
`CodeBastion: integrity check failed (file modified?)`.

Protected files may use domain locking, expiry dates and customer
watermarking. If the loader is missing, a protected file shows a message
asking the hosting provider to install CodeBastion.

## Supported

| Platform | PHP versions |
| --- | --- |
| cPanel / WHM (EasyApache) | 8.3 |
| CloudLinux (alt-php) | 8.3 |
| Linux VPS | 8.3 |

More PHP versions are being added.
