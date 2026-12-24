# Security Policy

## What the loader does

- It only activates when a PHP file is CodeBastion-protected. Normal PHP
  files are completely unaffected.
- It makes no network requests. There is no telemetry, tracking or
  phone-home behaviour.
- It does not read, collect or send your files, credentials or customer
  data anywhere.
- It does not modify websites, databases or server configuration beyond
  adding one `extension=codebastion.so` line to PHP's configuration.
- The installer is a plain, readable shell script (`install.sh`) — review
  it before running, as you should with any installer.
- It can be removed at any time by deleting `99-codebastion.ini` and
  `codebastion.so` from each PHP version and restarting PHP.

## Reporting a vulnerability

If you find a security issue in the loader or installer, please report it
privately by email to support@hostneed.com instead of opening a public
issue. Please include the PHP version, platform (cPanel / CloudLinux / VPS)
and steps to reproduce.

## Supported versions

Only the latest loader build in `loaders/` is supported.
