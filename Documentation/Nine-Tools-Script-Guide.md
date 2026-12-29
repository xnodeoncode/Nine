# Nine. - Nine Tools Script Guide

**Application Version:** v1.3.0  
**Database Schema Version:** v1.3.0  
**Last Updated:** 2026-12-22

## Purpose

The scripts included with Nine provide a **recovery control plane**, for the application.

While they are written to assist with installation, they are not merely convenience installers.

Key recovery surfaces targeted:

1. **Status and discovery**
   - Installed app version and path
   - Active desktop/Start integration
   - Toolset version
   - Database filename/schema
   - Backup availability
   - Last install manifest and logs

2. **Repair integration**
   - Windows: rerun the NSIS installer or locate its registered install path; recreate command wrappers/PATH and shortcuts.
   - Linux: reinstall desktop entries, command symlinks, FUSE/AppArmor integration, and synchronized utilities around an existing AppImage.
   - Never touch application data during repair.

3. **Safe launch/start**
   - Select the newest compatible installed executable.
   - Detect already-running instances.
   - Support explicit version/path overrides.
   - Capture startup logs and process exit status.

4. **Database rescue**
   - Check integrity without migration.
   - List database versions and backups.
   - Create/export backups.
   - Stage restores for the next startup.
   - Keep current databases with timestamped pre-restore names.
   - Block incompatible downgrade/schema opens.
   - Restore a known-compatible backup rather than creating a blank database silently.

5. **Installation recovery**
   - Preserve the previous executable/AppImage until replacement launches successfully.
   - Restore prior integration after failure.
   - Retain installer/download caches until verification passes.
   - Record installation actions in a manifest.
   - Return the real installer exit status.

6. **Schema-aware upgrade gate**
   - Compare application, schema, and target versions.
   - Permit forward migration with backup.
   - Refuse unsupported downgrade.
   - Explain the recovery command and compatible backup location.

7. **Quarantine, not deletion**
   - Move corrupt or unsupported databases to named rescue files.
   - Never delete them by default.
   - Preserve the encryption key.
   - Require typed confirmation for data/key deletion.

8. **Offline recovery**
   - Local install and validation
   - Repair, status, diagnose, and restore
   - No network dependency for recovery from local artifacts

9. **Logging**
   - Timestamped install, validation, diagnosis, repair, and restore logs
   - Print the log path last
   - Record source version, target version, resolved paths, and status
   - Never log credentials, database contents, or encryption keys

10. **Gated destructive actions**
    - Read-only by default
    - Dry-run/WhatIf support
    - Typed confirmation for data/key deletion
    - Explicit force only for automation
    - Exact-path checks that reject unsafe broad deletions

### Guiding Principle

> Recovery commands may preserve, copy, stage, and restore, but must never silently destroy the only usable version of the application or database.

## The User Entry Point

`nine-tool` (nine-tool.sh and nine-tool.ps1) is the supported user-facing wrapper on.

Use the wrapper whenever possible instead of calling internal scripts directly.

```text
nine-tool <command> [options]
```

## Linux

The Linux toolset is installed with the AppImage under:

```text
~/Applications/Nine/
~/Applications/Nine/Utilities/
```

It registers `nine`, `nine-tool`, and `nine-tool.sh` in the user's command path.

### Install and Validate

Install the latest published release:

```bash
nine-tool install
```

Install a specific release:

```bash
nine-tool install 1.3.0
```

Install from an extracted local release:

```bash
nine-tool install --local ~/Downloads/Nine-1.3.0-x86_64
```

Validate the latest release and prompt before installation:

```bash
nine-tool validate
```

Validate without installation:

```bash
nine-tool validate --latest --ci-mode
```

Validate a specific release or local artifact:

```bash
nine-tool validate 1.3.0 --ci-mode
nine-tool validate ~/Downloads/Nine-1.3.0-Linux-x86_64.tar.gz --ci-mode
nine-tool validate ~/Downloads/Nine-1.3.0-x86_64 --ci-mode
```

Validation checks:

- Release archive SHA-256
- Archive path safety
- Required AppImage and utility files
- Utility syntax and readability
- Install checksum manifest

### Start and Status

Launch the newest installed AppImage:

```bash
nine
```

or:

```bash
nine-tool start
```

Launch a specific installed version:

```bash
nine-tool start 1.3.0
```

Display the active installation manifest and integration status:

```bash
nine-tool status
```

### Repair

Repair the application version recorded in the current toolset:

```bash
nine-tool repair
```

Repair an explicit application version:

```bash
nine-tool repair 1.3.0
```

Both forms have identical behavior:

- If no version is provided, repair gets its target from the current toolset version.
- If a version is provided, repair gets its target from the command argument.
- If the targeted AppImage exists, repair treats the operation as restoration:
  - it confirms the file is present/readable
  - re-establishes desktop integration locally
  - It does not repeat installation-time checksum validation
- If the targeted AppImage is missing, repair treats the operation as a recovery installation:
  - it downloads the matching release
  - validates the archive SHA-256 and paths
  - restores the AppImage
  - rebuilds desktop integration
- Database files and existing backups are never deleted.

### Diagnose and Verify

Measure startup and diagnose the newest installation:

```bash
nine-tool diagnose
```

Diagnose a specific AppImage:

```bash
nine-tool diagnose ~/Applications/Nine/Nine-1.3.0-x86_64.AppImage
```

Verify packaged runtime behavior:

```bash
nine-tool verify \
  ~/Applications/Nine/Nine-1.3.0-x86_64.AppImage \
  --network
```

Verification covers:

- Application and web startup
- Loopback listener behavior
- Host-header protection
- Unexpected outbound connection attempts
- Isolated/offline network startup
- Process cleanup after shutdown

### Removal

Remove the newest installed AppImage but retain data:

```bash
nine-tool remove
```

Remove a specific installed version:

```bash
nine-tool remove 1.3.0
```

Preview a broader removal:

```bash
nine-tool remove --all --dry-run
```

Advanced data/key removal options are intentionally destructive and require explicit confirmation:

```bash
nine-tool remove --remove-data
nine-tool remove --remove-keychain
nine-tool remove --all
```

Do not remove the database key independently unless the database is also being discarded or a documented recovery plan is already available.

## Windows

The Windows toolset is stored per user under:

```text
%LOCALAPPDATA%\Nine\Utilities\
```

Application data remains separately under:

```text
%APPDATA%\Nine\
```

The application itself may be installed per user under `C:\%LOCALAPPDATA%\Nine` or for all users under `C:\Program Files\Nine`.

Utilities and command wrappers remain per user (installed in `C:\%LOCALAPPDATA%\Nine`), so each account retains its own
PATH registration and recovery tools.

After installation, open a new terminal and use `nine-tool` in Command Prompt,
Windows PowerShell, PowerShell 7, or Windows Terminal.

### Install and Validate

From a downloaded standalone script:

```powershell
.\nine-tool.ps1 install
```

Install a specific application version:

```powershell
.\nine-tool.ps1 install 1.3.0
```

Install from a downloaded Windows ZIP:

```powershell
.\nine-tool.ps1 install -Local C:\Downloads\Nine-1.3.0-Windows-x64.zip
```

Validate without installing:

```powershell
.\nine-tool.ps1 validate -CiMode
.\nine-tool.ps1 validate 1.3.0 -CiMode
```

Validate a local ZIP or extracted directory:

```powershell
.\nine-tool.ps1 validate -Local C:\Downloads\Nine-1.3.0-Windows-x64.zip -CiMode
.\nine-tool.ps1 validate -Local C:\Downloads\Nine-1.3.0 -CiMode
```

The Windows flow:

1. Resolves the GitHub Release.
2. Downloads the Windows ZIP and release checksum.
3. Verifies the archive SHA-256.
4. Rejects unsafe ZIP paths.
5. Verifies `Install/CHECKSUMS.sha256`.
6. Ensures required Setup and utility files exist.
7. Installs or retains the newest compatible toolset.
8. Runs the requested NSIS Setup executable.
9. Registers `nine-tool` and `nine` command wrappers.
10. Preserves `%APPDATA%\Nine`.

### Toolset and Application Versions Are Separate

Newer toolsets can manage earlier application releases.

Example:

```powershell
.\nine-tool.ps1 install 1.2.3
```

If the `nine-tool.ps1` script version is `v1.3.0`:

1. The v1.3.0 Windows release zip is staged.
2. The installed toolset is assessed. If from a previous release, the toolset is upgraded.
   - If from a newer release than the one being requested, or from the same release, then the installed toolset is left in place.
3. The requested `v1.2.3` application is installed.
4. The v1.3.0 toolset remains as the active and current toolset.

If, for example, `v1.4.0` tooling is already installed, the `v1.3.0` command does not replace it.

### Start and Status

Launch the registered installation:

```powershell
nine
```

or:

```powershell
nine-tool start
```

Display the registered executable, version, and latest installation manifest:

```powershell
nine-tool status
```

### Diagnosis and Repair

Windows diagnosis can discover an NSIS-installed executable or use an explicit
portable/setup executable path:

```powershell
nine-tool diagnose
nine-tool diagnose "C:\Downloads\Nine-1.3.0-x64-Portable.exe"
```

It reports startup timing, backend/web readiness, loopback listeners, database
files, and process cleanup. Separate timestamped stdout/stderr files and a
summary report are written under `%USERPROFILE%\Downloads\Nine\Logs`.

Windows NSIS installation is the authoritative application repair mechanism.

To repair the current application using the installer, Double-click the `Setup.exe` file or use enter the following command in the Windows Terminal:

```powershell
nine-tool install <current-version>
```

Using the installer does not add/remove the Nine Tools scripts nor the registrations.

### Uninstall

The NSIS package and Windows **Add or remove programs** are the authoritative
uninstall mechanism.

1. Go to Add / Remove Programs to uninstall Nine.

Uninstalling Nine should preserve:

```text
%APPDATA%\Nine\
```

which includes databases, backups, and the encryption key unless the
user explicitly removes these files separately.

Use the removal utility for portable files, toolset integration, or explicit
data/key cleanup:

```powershell
nine-tool remove -WhatIf
nine-tool remove -Only Nine-<app-version>-x64-Portable.exe
nine-tool remove -RemoveData
nine-tool remove -RemoveKeychain
nine-tool remove -All
```

`-RemoveRegistry` is opt-in and only removes exact Nine entries discovered under
the current user's uninstall registry. NSIS application removal remains
authoritative through Add or Remove Programs.

---

## Database Recovery Rules

The application and tooling must:

> Never silently create a new blank database because an existing database failed to open.

Before an upgrade, **the User should**:

1. Create an encrypted or unencrypted backup through Nine.
2. Copy an additional recovery backup outside `%APPDATA%\Nine` or
   `~/.config/Nine`.
3. Close all Nine processes.
4. Run `nine-tool validate` in the terminal or use the platform installer.
5. Confirm the target schema and database filename.

After an upgrade:

1. Launch the application and log in.
2. Confirm application and schema versions.
3. Confirm expected records are visible.
4. Confirm the previous database file remains available.
5. Retain the pre-migration backup until the upgrade is accepted.

The install tools do not provide database downgrade capability. An application using a new database schema,
uses a forward migration; rollback means using an earlier application version and it's compatible database.

## Safe Recovery Workflow

Use this sequence for a suspected broken installation:

1. Close Nine.
2. Run the platform `status` command.
3. Inspect the latest installation manifest and validation/packaging log.
4. Create or locate a database backup.
5. Run `diagnose` where supported.
6. Run platform repair or reinstall the same/current version.
7. Launch and verify application/schema versions.
8. Restore a compatible database backup only if necessary.
9. Do not run destructive data/key removal until recovery copies are confirmed.

For Linux:

```bash
nine-tool status
nine-tool diagnose
nine-tool repair
```

For Windows:

```powershell
nine-tool status
nine-tool install <current-version>
```

---

## Current Platform Differences

| Capability                         | Linux                           | Windows                                 |
| ---------------------------------- | ------------------------------- | --------------------------------------- |
| Public online install              | Implemented                     | Implemented in v1.3.0                   |
| Release SHA-256/archive validation | Implemented                     | Implemented                             |
| Local install                      | Extracted directory             | ZIP or extracted directory              |
| Application installer              | AppImage integration script     | NSIS Setup                              |
| Command registration               | Symlinks in `~/.local/bin`      | `.cmd` wrappers on user PATH            |
| Status                             | Implemented                     | Implemented                             |
| Start                              | Implemented                     | Implemented                             |
| Repair                             | Implemented                     | Re-run Setup/current install            |
| Diagnose                           | Implemented                     | Implemented for installed/portable EXE |
| Remove                             | Implemented with safety gates   | NSIS/Windows uninstall is authoritative |
| Runtime network verification       | `verify-build.sh`               | Platform-specific verification pending  |
| User data                          | `~/.config/Nine`                | `%APPDATA%\Nine`                        |
| Tool data                          | `~/Applications/Nine/Utilities` | `%LOCALAPPDATA%\Nine\Utilities`         |

---

## Packaging and Maintainer Commands

The maintainer wrapper is separate from the installed user tool:

```bash
./nt.sh validate
./nt.sh package
./nt.sh package --add-windows
./nt.sh verify-release
./nt.sh verify-release --network
```

`nine-tool` operates on published/released artifacts for users and recovery.
`nt.sh` operates on source, build, package, and release workflows for maintainers.

---

## Safety Rules

- Never replace a working toolset with an older toolset.
- Never place secrets, encryption keys, or database contents in logs.
- Never silently delete user data during install or repair.
- Never assume the newest application version is the newest database version.
- Preserve older application artifacts until the replacement is accepted.
- Prefer local/offline recovery when possible.
- Keep release assets and checksum manifests immutable after publication.
- Verify before install; install before destructive cleanup; recover before delete.
