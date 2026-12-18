# Nine. - Installation Guide

**Application Version:** v1.2.2  
**Database Schema Version:** v1.2.0  
**Last Updated:** 2026-12-16

This guide contains the installation requirements, platform-specific installation
steps, removal instructions, and common troubleshooting steps for Nine.

The placeholder `<app-version>` represents the version being installed. For
example, replace it with `1.2.2` in a filename such as
`Nine-1.2.2-x64-Setup.exe`.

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

### Tested Versions

| Distribution   | Status                                               |
| -------------- | ---------------------------------------------------- |
| Windows 11 Pro | Tested                                               |
| Windows 10     | Packaging target; additional release testing planned |

### Install Using the Windows Installer

---

The installer adds Nine to the Windows application list and Start menu. Desktop
and taskbar shortcuts can be created if desired.

1. Download `Nine-<app-version>-x64-Setup.exe`.
2. Double-click the installer.
3. Follow the wizard to accept the license, choose the installation folder, and
   optionally create a desktop shortcut.
4. Launch Nine from the Start menu or desktop shortcut.

### Run the Portable Release

---

The portable release does not use the Windows installer.

1. Download `Nine-<app-version>-x64-Portable.exe`.
2. Copy it to a suitable location.
3. Double-click it to run Nine.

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

### Uninstall

---

Back up the database before uninstalling if the data must be retained. See the
[Database Management Guide](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Database-Management-Guide.md).

- **Installer:** Open **Add or remove programs**, locate **Nine**, and select
  **Uninstall**.
- **Portable:** Delete `Nine-<app-version>-x64-Portable.exe`.

Uninstalling the installer or deleting the portable executable does not delete
the data and DPAPI-protected key under `%APPDATA%\Nine`.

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
- FUSE2 through `libfuse.so.2`
- A graphical desktop with standard GTK and graphics libraries
- A Secret Service provider, such as GNOME Keyring or KWallet

Nine has been tested with GNOME, Cinnamon, and KDE Plasma.

### Tested Distributions

---

| Distribution | Tested version          | FUSE2 package | Install command                |
| ------------ | ----------------------- | ------------- | ------------------------------ |
| RHEL         | 9 and later             | `fuse-libs`   | `sudo dnf install fuse-libs`   |
| Ubuntu       | 26.04.1 LTS             | `libfuse2t64` | `sudo apt install libfuse2t64` |
| Arch Linux   | Current rolling release | `fuse2`       | `sudo pacman -S fuse2`         |
| EndeavourOS  | Titan Nova              | `fuse2`       | `sudo pacman -S fuse2`         |

For older Ubuntu releases:

| Ubuntu version    | FUSE2 package |
| ----------------- | ------------- |
| 23.10 and earlier | `libfuse2`    |
| 24.04 and later   | `libfuse2t64` |

```bash
# Ubuntu 23.10 and earlier
sudo apt install libfuse2

# Ubuntu 24.04 and later
sudo apt install libfuse2t64
```

---

If FUSE mounting is unavailable, use the extract-and-run option:

```bash
./Nine-<app-version>-x86_64.AppImage --appimage-extract-and-run
```

### Online Install

---

For an online installation, download only the standalone `nine-tool.sh` release
asset. The tool downloads and verifies the required Linux archive.

```bash
cd ~/Downloads
chmod +x nine-tool.sh
```

For online download and installation, the installer applies executable
permissions to the downloaded AppImage and all bundled shell scripts.

Validate the latest release and optionally install after the readiness check:

```bash
./nine-tool.sh validate
```

Install a specific published version:

```bash
./nine-tool.sh validate <app-version>
./nine-tool.sh install <app-version>
```

Validation prompts `Install now? [y/N]`; answering `y` performs the installation.
Use `install` directly when separate validation is not needed.

Online installation requires `curl` or `wget`, `tar`, a system SHA-256 utility,
and the normal system CA certificate store. `./nine-tool.sh install` installs
the latest release; `--latest` is an optional explicit alias.

### Offline or Local Install

---

Download only the Linux release archive:

```text
Nine-<app-version>-Linux-x86_64.tar.gz
```

The archive contains the AppImage, documentation, checksums, installer, and a
copy of `nine-tool.sh`. Extract it and navigate to the utilities directory:

```bash
mkdir -p ~/Downloads/Nine-<app-version>
tar -xzf ~/Downloads/Nine-<app-version>-Linux-x86_64.tar.gz \
  -C ~/Downloads/Nine-<app-version>
cd ~/Downloads/Nine-<app-version>/Install/Utilities
chmod +x *.sh
chmod +x ../Nine-<app-version>-x86_64.AppImage
```

Validate the extracted release:

```bash
./nine-tool.sh validate /path/to/Nine-<app-version>
```

Validation checks release contents and system readiness, then prompts:

```text
Install now? [y/N]
```

To install directly without a validation prompt:

```bash
./nine-tool.sh install --local /path/to/Nine-<app-version>
```

To run without desktop integration, launch the AppImage directly:

```bash
cd /path/to/Nine-<app-version>
./Install/Nine-<app-version>-x86_64.AppImage
```

No desktop entry is created by the direct-run option. No network access is
required for the offline/local workflow.

### Desktop Integration

---

The desktop integration script makes the following changes:

1. Copies the AppImage to `~/Applications/Nine/`.
2. Copies the support scripts to `~/Applications/Nine/Utilities/`.
3. Creates the application launcher entry.
4. Installs the application icon under the user's local icon directory.
5. Checks for the FUSE2 library required by the current AppImage and, if needed,
   asks permission to install the distribution-specific FUSE2 package.
6. On a system using AppArmor, offers to install and load a Nine-specific
   AppArmor profile.
7. Records installed paths and system-level installation actions in
   `~/Applications/Nine/install-<timestamp>.manifest`.

The manifest records the validation result for each expected utility script,
desktop entry, icon, and registered command. A missing optional integration or
copy failure is recorded as `missing` with an error or warning count, but the
installer continues so successfully completed integration steps remain usable.
Review the manifest when an installation reports recorded errors.

The installer also registers `nine`, `nine-tool`, and `nine-tool.sh` in
`~/.local/bin`. If that directory is not already in `PATH`, the installer asks
before adding it to `~/.profile`. To start Nine from any directory:

```bash
nine
```

To select a specific installed or external AppImage:

```bash
nine /path/to/Nine-<app-version>-x86_64.AppImage
nine-tool start /path/to/Nine-<app-version>-x86_64.AppImage
```

Without a path, `nine` and `nine-tool start` use the newest AppImage in
`~/Applications/Nine`.

before adding it to `~/.profile`. After the registration takes effect, the
tool can be run from any directory:

```bash
nine-tool remove --help
nine-tool diagnose
nine-tool verify
nine-tool status
```

`nine-tool status` prints the newest timestamped installation manifest, including
the active AppImage, install paths, FUSE2/AppArmor actions, and the recorded
status of each utility, command, desktop entry, and icon.

To verify a release before installation:

```bash
# Validate the latest GitHub release and prompt after validation
nine-tool validate

# Validate a specific GitHub release; prompts before installation
nine-tool validate 1.2.2

# Validate a local release directory or Linux archive
nine-tool validate /path/to/v1.2.2
nine-tool validate /path/to/v1.2.2/Install
nine-tool validate /path/to/Nine-1.2.2-Linux-x86_64.tar.gz

# Validate without prompting in CI
nine-tool validate 1.2.2 --ci-mode
```

`validate` without a source means `--latest`. A version argument such as
`1.2.2` or `v1.2.2` selects that release from GitHub. A local directory may be
either the full release directory or its `Install` directory. Local directories
must contain the versioned AppImage, `Utilities` scripts, and a valid
`CHECKSUMS.sha256` or `CHECKSUMS.txt` manifest. Missing or invalid paths are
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
Install Guide for manual verification. If the release is valid but FUSE2 is
missing, the report identifies the **SYSTEM ACTION REQUIRED** state and links
to the FUSE2 installation section below.

With no argument, `nine-tool install` downloads and verifies the latest GitHub
release. Supply a version such as `1.2.2` to install that online release, or use
`--local /path/to/extracted-release` to install local release assets. Use
`nine-tool repair` to reinstall desktop integration for the newest installed
version, or supply a specific installed version:

```bash
nine-tool repair
nine-tool repair 1.2.2
```

The original downloaded AppImage is not removed. The installer does not silently
install system packages or change security policy. During removal, Nine leaves
FUSE2 installed because other applications may use it and offers to remove the
tracked Nine AppArmor profile.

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
nine-tool remove 1.2.2

# Permanently remove all versions, data, and the encryption key
nine-tool remove --all

# Remove desktop integration but keep every AppImage
nine-tool remove --keep-appimages

# Perform a non-interactive removal; status output is still displayed
nine-tool remove 1.2.2 --silent
```

`--dry-run` can be combined with no version, a specific version, `--all`,
`--keep-appimages`, data-removal options, or keychain-removal options. It previews
the plan without changing files or prompting.

### Linux Troubleshooting

---

#### FUSE2 library is missing

Current Nine AppImages require `libfuse.so.2` to mount their internal filesystem.
If Nine exits with an error similar to:

```text
dlopen(): error loading libfuse.so.2
```

install the FUSE2 package listed for the distribution in
[Tested Distributions](#tested-distributions).

If mounting is restricted, run:

```bash
./Install/Nine-<app-version>-x86_64.AppImage --appimage-extract-and-run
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
