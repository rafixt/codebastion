# CodeBastion for Python

Protect Python source code so it only runs with the free CodeBastion loader.
Protected files are encrypted (ChaCha20) and integrity-checked (HMAC-SHA256);
the original source is not readable in the protected file.

## Install the loader

```bash
curl -fsSL https://raw.githubusercontent.com/rafixt/codebastion/main/python/install.sh | bash
python3 -c "import codebastion_py; print(codebastion_py.version())"
```

From a clone, `./python/install.sh` also works; set `PYTHON=/path/to/python`
to choose the interpreter.

The loader is a compiled CPython extension, so each Python version needs its
own build:

| Python | Loader |
| --- | --- |
| 3.12 | Yes |

Other versions (3.8-3.13) are added on request.

## Running a protected file

```bash
python3 your_protected_file.py
```

If the loader is not installed, the file prints a short message asking to
install the free loader and exits.

Protected files can lock to a hostname/domain or machine-id, expire on a
date, and carry a hidden customer watermark.

## Encoding

Encoding is done by the CodeBastion owner only. Contact the owner to get
your Python files protected.

## Version 1.1.0

Adds online license check (72-hour grace cache), IP lock, and
anti-debug/anti-dump protection. Old protected files keep working.
