# Nine. - Advanced Troubleshooting Guide

**Application Version:** v1.3.0  
**Database Schema Version:** v1.3.0  
**Last Updated:** 2026-12-29  
**Audience:** Administrators, support users, and maintainers

## Contents

- [Scope](#scope)
- [Script Locations](#script-locations)
- [Command Reference](#command-reference)
- [Startup Troubleshooting](#startup-troubleshooting)
- [Build and Network Verification](#build-and-network-verification)
- [Log Capture](#log-capture)
- [Collecting Information for Support](#collecting-information-for-support)
- [Windows](#windows)

## Scope

This guide is for advanced troubleshooting, usually while working with the Nine
development team. Use the following guides for normal user operations:

- [Installation Guide](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Installation-Guide.md)
- [Database Management Guide](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Database-Management-Guide.md)

This guide covers advanced troubleshooting for supported Linux and Windows
releases. Linux uses the AppImage utility set; Windows uses the packaged
PowerShell utility set and the NSIS/portable distributions.

Examples use `<app-version>` in place of the installed release version.

Run the AppImage from its actual location.

Desktop-integration installation:

```bash
cd ~/Applications/Nine
chmod +x Nine-<app-version>-x86_64.AppImage
./Nine-<app-version>-x86_64.AppImage
```

Release download or another location:

```bash
cd /path/to/appimage
chmod +x Nine-<app-version>-x86_64.AppImage
./Nine-<app-version>-x86_64.AppImage
```

## Script Locations

| Location                         | Folder                                         |
| -------------------------------- | ---------------------------------------------- |
| Release download                 | `Install/Utilities/`                           |
| Desktop integration installation | `~/Applications/Nine/Utilities/`               |
| Packaged fallback                | `resources/bin/Utilities/` inside the AppImage |

Keep the utility scripts together because `nine-tool.sh` locates them relative
to its own folder.

If the external scripts are unavailable, mount the AppImage in one terminal:

```bash
cd /path/to/appimage
./Nine-<app-version>-x86_64.AppImage --appimage-mount
```

The command prints the exact mount path. In a second terminal, use that exact
path to copy the scripts:

```bash
cp /path/printed/by/appimage/resources/bin/Utilities/* "$HOME/"
```

Press `Ctrl+C` in the first terminal when finished. Do not copy from an arbitrary
`/tmp/.mount_Nine-*` path if multiple mounted AppImages exist.

## Command Reference

Run examples from the release `Install/Utilities/` folder or the copied
`~/Applications/Nine/Utilities/` folder.

```bash
chmod +x ./*.sh
./nine-tool.sh help
```

| Command                       | Runs                             | Purpose                                                      |
| ----------------------------- | -------------------------------- | ------------------------------------------------------------ |
| `install <AppImage>`          | `install-desktop-integration.sh` | Installs desktop integration                                 |
| `remove [options]`            | `nine-removal.sh`                | Removes integration, application, or selected data           |
| `diagnose [AppImage]`         | `diagnose-startup.sh`            | Measures startup and reports database files                  |
| `verify [AppImage] [options]` | `verify-build.sh`                | Verifies listeners, requests, and optional network isolation |

Options after the command name are passed directly to the selected script.

### Install

```bash
./nine-tool.sh install ../Nine-<app-version>-x86_64.AppImage
```

The installer copies the AppImage to `~/Applications/Nine/`, copies the utility
scripts to `~/Applications/Nine/Utilities/`, and creates the launcher entry.
For prerequisites and removal options, see the
[Installation Guide](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Installation-Guide.md).

### Remove

Preview before destructive removal:

```bash
./nine-tool.sh remove --dry-run
```

Use the script's help for removal scopes:

```bash
./nine-tool.sh remove --help
```

The removal script can delete the database data directory and saved encryption
key. Those options are separate from application removal and require explicit
confirmation. Back up first and retain the database password before deleting a
stored key.

### Diagnose

```bash
./nine-tool.sh diagnose
./nine-tool.sh diagnose /path/to/Nine-<app-version>-x86_64.AppImage
```

With no path, the newest installed Nine AppImage is selected. The script:

- Starts the AppImage
- Measures .NET backend and web-interface startup
- Reports database files
- Stops the instance it started
- Writes output to `/tmp/nine-startup.log`

Startup normally takes a few seconds. Report startup times consistently above
approximately 20 seconds, unless the system is under known resource pressure.

### Verify

```bash
./nine-tool.sh verify /path/to/Nine-<app-version>-x86_64.AppImage
./nine-tool.sh verify /path/to/Nine-<app-version>-x86_64.AppImage --network
```

The verification script checks:

- Whether the web interface and Electron socket bind to loopback
- Rejection of unsupported `Host` headers
- Unexpected Debug logging
- Outbound connection attempts
- Isolated-network and offline startup when `--network` is requested

The normal script requires `strace`, `ss`, `curl`, and `python3`.
The `--network` path also requires `unshare` and `ip`. The script reports missing
tools and asks before starting the checks.

Available options:

```text
--network       Run normal and isolated-network checks
--network-only  Skip the normal run and run isolated-network checks
--yes           Skip the initial confirmation prompt
--keep          Keep temporary verification files
```

Warnings are not automatically failures. Review warnings against the release
verification notes for that Nine version.

> **Data safety:** The normal verification flow starts Nine against the real user
> data folder and is designed to be read-only. Close other Nine windows, do not
> sign in during verification, and create a backup before investigating
> database-related behavior.

The script extracts the AppImage because `strace` cannot follow the normal
AppImage runtime mount. In an isolated network namespace, the script starts the test copy with
`--no-sandbox` because of namespace behavior. This is a test-only implementation
detail; do not add `--no-sandbox` to normal Nine launch instructions.

## Startup Troubleshooting

### Capture a First-Run Log

```bash
./Nine-<app-version>-x86_64.AppImage 2>&1 | tee "$HOME/nine.log"
```

If Nine does not start:

1. Confirm the AppImage has execute permission.
2. Confirm the Linux prerequisites in the Installation Guide.
3. Confirm no other Nine instance is running.
4. Capture a startup log.
5. Run `nine-tool.sh diagnose`.
6. Escalate with the exact error and redacted log.

### Slow Startup

Run:

```bash
./nine-tool.sh diagnose /path/to/Nine-<app-version>-x86_64.AppImage
```

Compare repeated runs. Startup duration can vary with initial filesystem cache,
database migration, encrypted-database unlock, and system load. Report repeated
slow runs rather than a single cold-start result.

### FUSE, AppArmor, or Sandbox Failure

Use the
[Installation Guide](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Installation-Guide.md#linux)
for:

- Missing `fusermount3` or `/dev/fuse`
- Unavailable AppImage runtime mounting
- `chrome-sandbox` errors
- Ubuntu AppArmor profiles
- Hardened-kernel namespace restrictions
- `noexec` mounts

Do not work around these by routinely disabling the Electron sandbox.

## Build and Network Verification

Use `verify-build.sh` after a packaging change or when investigating network
behavior.

```bash
./nine-tool.sh verify /path/to/Nine-<app-version>-x86_64.AppImage
```

Use `--network` only when the host supports unprivileged user and network
namespaces:

```bash
./nine-tool.sh verify /path/to/Nine-<app-version>-x86_64.AppImage --network
```

If the isolated test cannot create a network namespace, treat that as a host
capability issue unless the normal verification checks also fail.

## Log Capture

Nine writes diagnostic output to the terminal. Enable additional detail for one
run:

```bash
Logging__LogLevel__Nine=Debug \
  ./Nine-<app-version>-x86_64.AppImage 2>&1 | tee "$HOME/nine-debug.log"
```

To enable framework Debug output as well:

```bash
Logging__LogLevel__Default=Debug \
  ./Nine-<app-version>-x86_64.AppImage 2>&1 | tee "$HOME/nine-debug.log"
```

Framework Debug logging is substantially more verbose.

### Review Logs Before Sharing

Remove or redact:

- User and tenant names
- Email addresses and phone numbers
- Property addresses
- Payment or account identifiers
- Local user paths
- IP addresses
- Tokens, passwords, encryption keys, and API keys
- Backup file names that expose sensitive details

Do not send a database, database backup, or encryption-key file unless explicitly
requested through an approved secure channel.

## Collecting Information for Support

Provide:

1. Nine application version and installation format
2. Operating system, version, and desktop environment
3. Exact error text
4. Steps to reproduce
5. Output from `nine-tool.sh diagnose`
6. Redacted startup log
7. Output from `nine-tool.sh verify` when the issue involves network behavior
8. Whether the database is encrypted
9. Whether the issue began after an application or operating-system update

Do not include database files, backups, encryption keys, passwords, or production
tenant data.

## Windows

For Windows:

- Capture console output by launching Nine from `cmd.exe` or PowerShell.
- Use `nine-tool status`, `nine-tool diagnose`, or `nine-tool install <version>`
  for installed/portable startup diagnosis and application repair.
- Use **Add or Remove Programs** for the installer build.
- Delete the executable for the portable build, or use `nine-tool remove`.
- Follow the
  [Windows troubleshooting section](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Installation-Guide.md#windows-troubleshooting)
  for SmartScreen, Defender, portable extraction, and data-location guidance.
- Use the
  [Database Management Guide](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Database-Management-Guide.md)
  for backup, encryption, restore, and reset issues.

When requesting help, include the exact Windows version and build, along with the
installer or portable artifact name.

---

**Start with Nine.** <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/house.svg" width="16" height="16" alt="">
