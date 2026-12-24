# CodeBastion Loader

Run CodeBastion-protected PHP and Python files. Protected files run
normally, but their source code is not readable. This repository provides
the free **loader** for each language; the encoder is private.

## PHP

Install for every PHP version on a cPanel, CloudLinux or VPS server
(one command, as root):

```bash
curl -fsSL https://raw.githubusercontent.com/rafixt/codebastion/main/install.sh | sudo bash
```

Details: [php/README.md](php/README.md)

## Python

```bash
curl -fsSL https://raw.githubusercontent.com/rafixt/codebastion/main/python/install.sh | bash
```

Details: [python/README.md](python/README.md)

## Layout

| Folder | Contents |
| --- | --- |
| `php/` | PHP loader builds (7.4, 8.0-8.6), installer, uninstaller |
| `python/` | Python loader builds, installer |

Checksums for all loader binaries are in `SHA256SUMS.txt`.
