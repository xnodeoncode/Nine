# Nine. - Installation Guide

**Application Version:** v1.3.0  
**Database Schema Version:** v1.3.0  
**Last Updated:** 2026-12-29

This guide contains the installation requirements, platform-specific installation
steps, removal instructions, and common troubleshooting steps for Nine.

The placeholder `<app-version>` represents the version being installed. For
example, replace it with `1.2.3` in a filename such as
`Nine-1.2.3-x64-Setup.exe`.

## General Requirements

- 2-core CPU, 1.5 GHz or faster
- 8 GB RAM
- 2 GB available disk space (4 GB recommended)
- 1280×800 display (1920×1080 recommended)
- A writable user data directory

The application includes its own .NET runtime, Electron, SQLite/SQLCipher, and PDF
components. A separate .NET, Electron, Node.js, WebView2, or database installation
is not required.

Choose the appropriate platform section:

- [Windows](#windows)
- [Linux](#linux)

## Windows

### Requirements

- 64-bit x86-64 Windows 10 or Windows 11
- Current Windows updates
- Standard Windows graphics drivers
- Write access to `%APPDATA%\Nine`
- Write access to `%TEMP%` for the portable release

The Windows installer is per-user and normally does not require administrator
rights.

### Online Install and Validation

Download the standalone `nine-tool.ps1` from the GitHub Release, then run the
Windows public release flow:

```powershell
# Validate the latest public release without installing it
.\nine-tool.ps1 validate -CiMode

# Validate a specific version, with an optional installation prompt
.\nine-tool.ps1 validate 1.3.0

# Download, validate, and install the latest public release directly
.\nine-tool.ps1 install
```

`nine-tool.ps1` downloads the version's Windows ZIP and release checksum from
GitHub, validates the ZIP against SHA-256, rejects unsafe archive paths, checks
the packaged `Install/CHECKSUMS.sha256`, and then runs the NSIS setup.
Draft releases are excluded from this public flow. When a newer `nine-tool.ps1`
installs an older verified release, it preserves the newer installed toolset in
the same way as the Linux tool. The new tool remains available after the older
application version's setup completes. The standalone command downloads the
Windows ZIP containing the complete synchronized PowerShell utility set, so
`nine-tool.ps1`, installer integration, removal, and diagnostics are installed
as one toolset.

The installer registers per-user `nine-tool` and `nine` command wrappers under
`%LOCALAPPDATA%\Nine\Utilities` and adds that directory to the user's `PATH`.
Open a new terminal after installation, then use:

```powershell
nine-tool validate -CiMode
nine-tool install 1.3.0
nine-tool status
nine-tool start
```

The commands are registered through `.cmd` wrappers on the current user's
`PATH`, so the following work in Command Prompt, Windows PowerShell, PowerShell
7, and Windows Terminal profiles:

```text
nine-tool validate -CiMode
nine-tool install 1.3.0
nine
```

An already-open terminal must be restarted before the updated user `PATH` is
visible.

For a downloaded local ZIP:

```powershell
.\nine-tool.ps1 validate -Local C:\Downloads\Nine-1.3.0-Windows-x64.zip -CiMode
.\nine-tool.ps1 install -Local C:\Downloads\Nine-1.3.0-Windows-x64.zip
```

### Tested Versions

| Distribution | Status                                               |
| ------------ | ---------------------------------------------------- |
| Windows 11   | Tested                                               |
| Windows 10   | Packaging target; additional release testing planned |

### Install Using the Windows Installer

---

The installer adds Nine to the Windows application list and Start menu. Desktop
and taskbar shortcuts can be created if desired.

1. Download `CHECKSUMS.sha256` and
   `Nine-<app-version>-x64-Setup.exe`.
2. Verify the executable against the published checksum:
   ```powershell
   Get-FileHash .\Nine-<app-version>-x64-Setup.exe -Algorithm SHA256
   ```
   Locate the line for `Nine-<app-version>-x64-Setup.exe` in the downloaded
   checksum file. The hash printed by PowerShell must match that line exactly.
   Do not run the executable if the hashes differ.
3. Double-click the installer.
4. Follow the wizard to accept the license, choose the installation folder, and
   optionally create a desktop shortcut.
5. Launch Nine from the Start menu or desktop shortcut.

### Run the Portable Release

---

The portable release does not use the Windows installer.

1. Download `CHECKSUMS.sha256` and
   `Nine-<app-version>-x64-Portable.exe`.
2. Verify the executable against the published checksum:
   ```powershell
   Get-FileHash .\Nine-<app-version>-x64-Portable.exe -Algorithm SHA256
   ```
   Locate the line for `Nine-<app-version>-x64-Portable.exe` in the downloaded
   checksum file. The hash printed by PowerShell must match that line exactly.
   Do not run the executable if the hashes differ.
3. Copy it to a suitable location.
4. Double-click it to run Nine.

The portable executable is a self-extracting Electron package and needs access to
a writable `%TEMP%` directory.

> **Important:** The portable executable can be stored on another drive, but the
> database and Windows DPAPI-protected encryption key are stored under
> `%APPDATA%\Nine`. Moving only the executable does not move the application data.

### First Launch

---

Search for **Nine** in the Start menu, or run the portable executable directly.

On first launch, Nine displays the registration page. Continue to
[Step 2: Create an Account and Organization](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Quick-Start-Guide.md#step-2-create-an-account-and-organization-2-minutes)
in the Quick Start Guide.

### Uninstall Windows

---

Back up the database before uninstalling if the data must be retained. See the
[Database Management Guide](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Database-Management-Guide.md).

- **Windows Installer:** Open **Add or remove programs**, locate **Nine**, and select
  **Uninstall**.
- **Portable:** Delete `Nine-<app-version>-x64-Portable.exe`.

Uninstalling the installer or deleting the portable executable does not delete
the data and DPAPI-protected key under `%APPDATA%\Nine`.

To clean up portable executables, toolset commands, data, or the encryption key,
use the packaged PowerShell removal utility:

```powershell
nine-tool remove -WhatIf
nine-tool remove -Only Nine-<app-version>-x64-Portable.exe
nine-tool remove -RemoveData
nine-tool remove -RemoveKeychainOnly
```

Removing data or the encryption key requires typing `DELETE`. Use Add or remove
programs for the NSIS-installed application itself.

### Windows Troubleshooting

---

#### SmartScreen or an unknown publisher warning

The current Windows executables are unsigned, so Windows SmartScreen or Defender
may display an unknown-publisher warning.

Before continuing:

1. Download Nine only from the official release page.
2. Verify the file against the published SHA-256 checksum.
3. Do not bypass Defender or SmartScreen for an unverified file.

Organization-managed Windows policies may prevent an unsigned application from
running even after the checksum has been verified.

#### Portable application cannot start

Confirm that:

- The executable has not been blocked by Windows security controls.
- `%TEMP%` is writable and has enough free space.
- The executable is not stored on a restricted network or removable location.
- The Windows graphics drivers are current.

#### Database key cannot be recovered

Nine uses Windows DPAPI to protect the database key for the current Windows user
and machine. Moving the database to another user profile or computer does not
automatically transfer access to the encrypted database key.

Keep the database backup and password in a secure location as described in the
[Database Management Guide](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Database-Management-Guide.md).

## Linux

### Requirements

- 64-bit x86-64 Linux
- glibc 2.29 or newer
- `fusermount3` and Linux FUSE support at `/dev/fuse` for normal mounted launch
- The documented extract-and-run fallback when mounted launch is unavailable
- A graphical desktop with standard GTK and graphics libraries
- A Secret Service provider, such as GNOME Keyring or KWallet

### Online Install (Recommended)

---

For an online install, download the standalone [`nine-tool.sh`](https://github.com/xnodeoncode/Nine/releases) installation script for the release. This script downloads and validates the AppImage along with system requirments to confirm readiness and walks the user through the installation process.

#### Open terminal in the download folder

```bash
# Navigate to the folder where the script is saved.
cd /path/to/downloaded script (i.e. ~/Downloads/nine-tool.sh)

# Make the script executable
chmod +x nine-tool.sh

# begin system validation and application download
./nine-tool.sh validate
```

The purpose of validation is to confirm that the required prerequisites are
present and that the AppImage is valid. If the system passes validation, you
will be prompted to continue with automated installation.
See [Offline or Local Install](#offlinelocal-install) for local components.

To validate and install a specific version (v1.2.0 or later):

```bash
./nine-tool.sh validate <app-version>

# To begin installation and skip the validation step.
# Run:
./nine-tool.sh install <app-version>
```

The automated online workflow supports v1.2.0 and later. v1.0.0 and v1.1.0 did
not publish a Linux archive or the current `Utilities` layout; they provided
direct AppImage assets and a release-specific `install-desktop-integration.sh`.
Use the exact installer and `INSTALL.md` published with that older release for
a manual installation. `nine-tool.sh` rejects those versions explicitly rather
than silently using mismatched or incomplete installer behavior.

Validation prompts `Install now? [y/N]`; answering `y` performs the installation.
Use `install` directly when separate validation is not needed.

Online installation requires `curl` or `wget` to download the assets, `tar` to
extract the files, a system SHA-256 utility to verify checksums, and the normal
system CA certificate store (typically included by default with the operating
system).

`./nine-tool.sh install` automatically selects and installs the latest release.
Using the `--latest` is an optional explicit alias to do the same thing.

When an existing Nine database is detected, installation pauses before changing
application files. Open the currently installed Nine application and create a
backup:

1. Open **Application → Manage Database**.
2. Select **Create Manual Backup** and wait for confirmation.
3. Optionally, create **Export Unencrypted Backup** as an additional portable
   recovery copy and store it securely outside the Nine data folder.
4. Close Nine completely.
5. Return to the terminal and type `CONTINUE`.

The unencrypted backup is sensitive. Keep it secure and delete it only after
the new version has been verified.

### Offline/Local Install

---

Download the Linux release archive. It contains the AppImage, documentation,
checksums, installer, and a copy of `nine-tool.sh`:

```text
Nine-<app-version>-Linux-x86_64.tar.gz
```

Navigate to the folder where the file was downloaded and double-click to extract the contents.

If using the terminal, create the destination directory, then extract the contents using tar:

```bash
# create directory
mkdir -p ~/Downloads/Nine-<app-version>-x86_64

# extract contents to the directory created
tar -xzf ~/Downloads/Nine-<app-version>-Linux-x86_64.tar.gz -C ~/Downloads/Nine-<app-version>-x86_64

# navigate to the install directory
cd ~/Downloads/Nine-<app-version>-x86_64/Install/Utilities
```

Validate the extracted release:

```bash
# If using the commands above, validate the extracted release folder.
bash ./nine-tool.sh validate ~/Downloads/Nine-<app-version>-x86_64
```

Validation checks release contents and system readiness, then prompts:

```text
Install now? [y/N]
```

To install directly without a validation prompt:

```bash
bash ./nine-tool.sh install --local ~/Downloads/Nine-<app-version>-x86_64
```

The same database-backup confirmation occurs before local installation when an
existing database is found.

To run without desktop integration, launch the AppImage directly:
**NOTE:** No desktop entry is created by the direct-run option. Network access is not required for the offline/local workflow.

```bash
# navigate to the directory
cd ~/Downloads/Nine-<app-version>-x86_64

# make the appimage executable
chmod +x Install/Nine-<app-version>-x86_64.AppImage

# run the application
./Install/Nine-<app-version>-x86_64.AppImage
```

Files in the downloaded archive are intentionally not executable by default.
When installation is selected, Nine copies the files into
`~/Applications/Nine/` and grants execute permission to the installed
utilities and AppImage. The direct-run method explicitly grants permission to
the AppImage because the user chose to execute it without installation.

### Desktop Integration

---

The desktop integration script makes the following changes:

1. Creates `~/Applications/Nine/` and copies the recovery/utilities scripts to
   `~/Applications/Nine/Utilities/`.
2. Registers `nine`, `nine-tool`, and `nine-tool.sh` under `~/.local/bin` so the
   tool remains available if a later installation step fails.
3. Optionally adds `~/.local/bin` to `PATH`.
4. Confirms the distribution and checks `fusermount3` plus `/dev/fuse`. Current
   Nine AppImages embed their runtime and library, but normal mounted launch
   still needs the system FUSE3 helper. The installer can install the
   distribution's `fuse3` package after confirmation.
5. Copies the AppImage to `~/Applications/Nine/`.
6. On a system using AppArmor, offers to install and load a Nine-specific
   AppArmor profile.
7. Creates the application launcher entry and icon.
8. Records installed paths and system-level installation actions in
   `~/Applications/Nine/install-<timestamp>.manifest`.

The utility scripts are installed as a synchronized toolset. Their version
matches the application release that provided them. Installing an older Nine
AppImage does not downgrade a newer installed toolset; the AppImage version and
active desktop target may change, while the utilities remain at the newest
version available.

Validation does make changes to your system.
File copy and script registration steps begin only after the user answers `y` to the
post-validation install prompt or starts the installation directly.

The manifest records the validation result for each expected utility script,
desktop entry, icon, and registered command. A missing optional integration or
copy failure is recorded as `missing` with an error or warning count, but the
installer continues so successfully completed integration steps remain usable.

To review validation errors, use the status command:

```bash
nine-tool status
```

The installer also registers `nine`, `nine-tool`, and `nine-tool.sh` in
`~/.local/bin`. If that directory is not already in `PATH`, the installer asks
before adding it to `~/.profile`.

Refresh the current shell after installation:

```bash
source ~/.profile
```

Opening another terminal may not reload `~/.profile` on some desktop
distributions. Log out and back in if the profile is not sourced manually.

This allows users to start Nine from any directory using:

```bash
nine
```

To select a specific installed version use `nine <version>`:

```bash
nine 1.2.3
nine v1.2.3
```

If that version is unavailable, `nine` reports:

```text
Nine 1.2.3 was not found in /home/user/Applications/Nine.
```

To select an external AppImage path:

```bash
# Start a specific external AppImage with nine
nine /path/to/Nine-<app-version>-x86_64.AppImage

# Start a specific external AppImage using nine-tool
nine-tool start /path/to/Nine-<app-version>-x86_64.AppImage
```

Without a version or path, `nine` and `nine-tool start` use the newest AppImage
in `~/Applications/Nine`.

After the registration takes effect, the
tool can be run from any directory:

```bash
nine-tool remove --help
nine-tool diagnose
nine-tool verify
nine-tool status
```

`nine-tool status` prints the newest timestamped installation manifest, including
the active AppImage, install paths, AppImage runtime, FUSE helper/device state,
AppArmor actions, and the recorded status of each utility, command, desktop
entry, and icon.

To verify a release before installation:

```bash
# Validate the latest GitHub release and prompt after validation
nine-tool validate

# Validate a specific GitHub release; prompts before installation
nine-tool validate 1.2.3

# Validate a local release directory or Linux archive
nine-tool validate /path/to/v1.2.3
nine-tool validate /path/to/v1.2.3/Install
nine-tool validate /path/to/Nine-1.2.3-Linux-x86_64.tar.gz

# Validate without prompting in CI (primarily for use by Continuous Integration workflows)
nine-tool validate 1.2.3 --ci-mode
```

`validate` without a source means `--latest`. A version argument such as
`1.2.3` or `v1.2.3` selects that release from GitHub. A local directory may be
either the full release directory or its `Install` directory. Local directories
must contain the versioned AppImage, `Utilities` scripts, and a valid
`CHECKSUMS.sha256` manifest. Missing or invalid paths are
listed individually before validation stops. The report then suggests retrying
against the complete published release for local-input failures. If the
published GitHub archive itself is incomplete, validation warns against
installing it and directs the user to report the broken release or use a prior
release; an individual user cannot restore files that were never published.
CI mode performs the same validation, reports `Installation skipped in CI
mode.`, and never prompts to install.

If installation is declined after validation, Nine removes the temporary
download and extracted files. The original local archive is never deleted when
a local path is supplied. Use `--keep-download` to retain downloaded validation
files for inspection.

The validation report is written both to the terminal and to:

```text
~/Downloads/nine-<app-version>-validation.log
```

Validation uses `~/Downloads` because `~/Applications/Nine` does not exist until
installation succeeds. The log remains available if validation fails or
installation is declined.

Validation distinguishes invalid release files from system prerequisites. If
the release is invalid, the report links to the matching release page and this
Install Guide for manual verification. If the release is valid but the
self-contained AppImage runtime cannot execute, the report identifies the
**SYSTEM ACTION REQUIRED** state and links to the runtime troubleshooting
section below.

With no argument, `nine-tool install` downloads and verifies the latest GitHub
release. Supply a version such as `1.2.3` to install that online release, or use
`--local /path/to/extracted-release` to install local release assets. Use
`nine-tool repair` to reinstall desktop integration for the newest installed
version, or supply a specific installed version:

```bash
nine-tool repair
nine-tool repair 1.2.3
```

The original downloaded AppImage is not removed. The installer does not silently
install FUSE compatibility packages or change security policy. It may leave
system packages installed by an older Nine release untouched because other
applications may use them, and it offers to remove the tracked Nine AppArmor
profile.

### First Launch

---

Search for **Nine** in the application launcher if desktop integration was
installed. Otherwise, run the AppImage directly.

On first launch, Nine displays the registration page. Continue to
[Step 2: Create an Account and Organization](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Quick-Start-Guide.md#step-2-create-an-account-and-organization-2-minutes)
in the Quick Start Guide.

### Uninstall

---

Back up the database before uninstalling if the data must be retained. See the
[Database Management Guide](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Database-Management-Guide.md).

After desktop integration installation, use the registered command:

```bash
nine-tool remove --help
```

If an older AppImage was installed after a newer release and changed the desktop
launcher, repair the integration with the newest installed AppImage:

```bash
nine-tool repair
```

To repair a specific installed version:

```bash
nine-tool repair <app-version>
```

Repair recreates the desktop entry, utility copies, global command links,
timestamped manifest, and system-integration checks for the selected installed
version.

If the command registration is not available, use the copied script directly:

```bash
~/Applications/Nine/Utilities/nine-tool.sh remove --help
```

Common uses:

```bash
# Preview the removal without changing files
nine-tool remove --dry-run

# Remove the newest installed version and retain data
nine-tool remove

# Remove one specific installed version and retain data
nine-tool remove 1.2.3

# Permanently remove all versions, data, and the encryption key
nine-tool remove --all

# Remove desktop integration but keep every AppImage
nine-tool remove --keep-appimages

# Perform a non-interactive removal; status output is still displayed
nine-tool remove 1.2.3 --silent
```

`--dry-run` can be combined with no version, a specific version, `--all`,
`--keep-appimages`, data-removal options, or keychain-removal options. It previews
the plan without changing files or prompting.

### Linux Troubleshooting

---

#### AppImage mounting is unavailable

Current Nine AppImages use electron-builder's self-contained static AppImage
runtime. They do not dynamically load `libfuse.so.2` or `libfuse.so.3`, but
normal mounted launch still invokes the system FUSE helper, `fusermount3`, and
requires the kernel FUSE device `/dev/fuse`. The FUSE helper package does not
replace the embedded AppImage runtime.

Install the system package that provides `fusermount3`:

| Distribution | FUSE3 package | Install command            |
| ------------ | ------------- | -------------------------- |
| RHEL/Fedora  | `fuse3`       | `sudo dnf install fuse3`   |
| Ubuntu       | `fuse3`       | `sudo apt install fuse3`   |
| Arch Linux   | `fuse3`       | `sudo pacman -S fuse3`     |
| EndeavourOS  | `fuse3`       | `sudo pacman -S fuse3`     |

If the host has no FUSE device or does not permit user-space filesystem
mounting, Nine may still start with the extraction fallback:

```bash
./Nine-<app-version>-x86_64.AppImage --appimage-extract-and-run
```

Nine has been tested with GNOME, Cinnamon, and KDE Plasma.

### Tested Distributions

---

| Distribution | Tested version          |
| ------------ | ----------------------- |
| RHEL         | 9 and later             |
| Ubuntu       | 26.04.1 LTS             |
| Arch Linux   | Current rolling release |
| EndeavourOS  | Titan Nova              |

---

If AppImage mounting remains unavailable after confirming `fusermount3`,
`/dev/fuse`, kernel support, and security policy, use the extraction fallback:

```bash
./Nine-<app-version>-x86_64.AppImage --appimage-extract-and-run
```

#### Chromium sandbox is not configured (AppArmor profile needed)

Ubuntu may report:

```text
The SUID sandbox helper binary was found, but is not configured correctly.
Rather than run without sandboxing, I'm aborting now.
You need to make sure that chrome-sandbox is owned by root and has mode 4755.
```

To resolve this create an AppArmor profile for the specific `Nine-<app-version>-x86_64.AppImage` file.
This will allow the application to use its sandbox without weakening system-wide security.

On any Linux system with AppArmor enabled and the AppArmor parser available, the
installer detects the sandbox policy and offers to create and load this profile.
It asks for confirmation before using `sudo`.

If the profile step was skipped or needs to be configured manually:

1. Create the profile:

   ```bash
   sudo nano /etc/apparmor.d/nine-appimage
   ```

2. Add the configuration, adjusting the path and application version if needed:

   ```text
   abi <abi/4.0>,
   include <tunables/global>

   profile nine-appimage @{HOME}/Applications/Nine/Nine-*-x86_64.AppImage flags=(unconfined) {
     userns,
   }
   ```

3. Save the file, then reload it:

   ```bash
   sudo apparmor_parser -r /etc/apparmor.d/nine-appimage
   ```

4. Launch Nine normally:

   ```bash
   ./Applications/Nine/Nine-<app-version>-x86_64.AppImage
   ```

Do not change permissions on a temporary `.mount_*` directory; it is recreated
for each launch. Do not routinely use `--no-sandbox`, because it disables an
Electron security boundary.

#### Hardened kernel

Electron may fail to create its sandbox when the kernel disables unprivileged user
namespaces. Check the current setting:

```bash
sysctl kernel.unprivileged_userns_clone
```

A value of `0` means unprivileged user namespaces are disabled. Kernel namespace
settings, AppArmor, and SELinux are separate controls. Do not weaken system
security solely to run Nine; consult the distribution documentation or system
administrator.

#### Incompatible system libraries or glibc

Nine bundles most application libraries, but it still uses host system libraries
and graphics drivers. An older glibc version may cause an error similar to:

```text
GLIBC_2.XX not found
```

The current Linux payload requires glibc 2.29 or newer. Use a supported operating
system update rather than replacing glibc manually. Also update the system C/C++
runtime and graphics/Mesa packages through the distribution package manager.

#### Executable permissions or a `noexec` mount

Ensure the AppImage is executable:

```bash
chmod +x Install/Nine-<app-version>-x86_64.AppImage
```

The containing filesystem must permit execution. Nine may fail when stored on a
device or network share mounted with `noexec`. Move it to a normal executable
filesystem, such as the user's home directory.

## Advanced Troubleshooting

For startup timing, build verification, log capture, and network diagnostics, see
the [Advanced Troubleshooting Guide](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Advanced-Troubleshooting-Guide.md).

---

**Start with Nine.** <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/house.svg" width="16" height="16" alt="">
