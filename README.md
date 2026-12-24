# CodeBastion Loader

Run CodeBastion-protected PHP and Python files. Protected files run
normally, but their source code is not readable. This repository provides
the free **loader** for each language; the encoder is private.

## Install (PHP + Python, one command)

Installs both loaders: PHP for every PHP version on a cPanel, CloudLinux
or VPS server, and the Python loader for python3 (as root):

```bash
curl -fsSL https://raw.githubusercontent.com/rafixt/codebastion/main/install.sh | sudo bash
```

Python only:

```bash
curl -fsSL https://raw.githubusercontent.com/rafixt/codebastion/main/python/install.sh | bash
```

Details: [php/README.md](php/README.md) · [python/README.md](python/README.md)

## Layout

| Folder | Contents |
| --- | --- |
| `php/` | PHP loader builds (7.4, 8.0-8.6), installer, uninstaller |
| `python/` | Python loader builds, installer |

Checksums for all loader binaries are in `SHA256SUMS.txt`.

## Loader 1.1.0 features

- **License check:** protected files can carry a license ID; the loader
  checks it online at runtime (72-hour grace cache if the license server
  is briefly unreachable; a disabled license stops the file).
- **IP lock:** a file can be locked to specific server IPs.
- **Anti-debug:** loaders refuse to run under a tracer/debugger and
  disable core dumps. This raises the bar; it is not unbreakable against
  root or a patched loader.
