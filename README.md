# CodeBastion Loader

Run CodeBastion-protected PHP files. Protected files run normally, but
their source code is not readable. This repository provides the free
**loader**; the encoder is private.

## Install

One command installs the loader for every PHP version on a cPanel,
CloudLinux or VPS server (run as root):

```bash
curl -fsSL https://raw.githubusercontent.com/rafixt/codebastion/main/install.sh | sudo bash
```

Uninstall:

```bash
curl -fsSL https://raw.githubusercontent.com/rafixt/codebastion/main/uninstall.sh | sudo bash
```

## Layout

| Path | Contents |
| --- | --- |
| `install.sh` | One-command installer (all PHP versions) |
| `uninstall.sh` | Removes the loader from every PHP version |
| `php/loaders/` | Loader builds for PHP 7.4 and 8.0-8.6 |
| `php/README.md` | PHP loader details |
| `SHA256SUMS.txt` | Checksums for all loader binaries |
| `LICENSE` | License |
| `SECURITY.md` | Security policy |

## Loader features

- **Domain lock:** a file can be locked to one domain (subdomains allowed).
- **Expiry:** a file can stop working after a set date.
- **Watermark:** hidden customer mark inside the file.
- **License check:** protected files can carry a license ID; the loader
  checks it online at runtime (72-hour grace cache if the license server
  is briefly unreachable; a disabled license stops the file).
- **IP lock:** a file can be locked to specific server IPs.
- **Anti-debug:** the loader refuses to run under a tracer/debugger and
  disables core dumps. This raises the bar; it is not unbreakable against
  root or a patched loader.
- **Integrity check:** modified protected files are rejected.
