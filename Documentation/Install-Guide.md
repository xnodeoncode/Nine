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

### Download and Prepare

---

Download and extract the compressed release containing the AppImage. The extracted
folder should contain `Documentation`, `Install`, and this guide.

```bash
cd ~/Downloads/Nine-<app-version>-Linux-x86_64

chmod +x Install/Utilities/*.sh
chmod +x Install/Nine-<app-version>-x86_64.AppImage
```

### Run Without Desktop Integration

---

Launch Nine directly from the extracted release:

```bash
./Install/Nine-<app-version>-x86_64.AppImage
```

No desktop entry is created with this option.

### Install Desktop Integration

---

To add Nine to the application launcher:

```bash
./Install/Utilities/nine-tool.sh install \
  Install/Nine-<app-version>-x86_64.AppImage
```

The optional desktop integration script:

1. Copies the AppImage to `~/Applications/Nine/`.
2. Copies the support scripts to `~/Applications/Nine/Utilities/`.
3. Creates the application launcher entry.
4. Installs the application icon under the user's local icon directory.

The script does not remove the original downloaded AppImage.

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

Use the removal tool copied to the Utilities folder:

```bash
cd ~/Applications/Nine
chmod +x Utilities/*.sh
./Utilities/nine-tool.sh remove --help
```

Common uses:

```bash
cd ~/Applications/Nine

# Preview the removal without changing files
./Utilities/nine-tool.sh remove --dry-run

# Remove the launcher, icon, and AppImages; retain data
./Utilities/nine-tool.sh remove

# Permanently remove the application, data, and encryption key
./Utilities/nine-tool.sh remove --all
```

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

#### Chromium sandbox is not configured

Ubuntu may report:

```text
The SUID sandbox helper binary was found, but is not configured correctly.
Rather than run without sandboxing, I'm aborting now.
You need to make sure that chrome-sandbox is owned by root and has mode 4755.
```

During Ubuntu testing, the working resolution was to create an AppArmor profile
for the specific Nine AppImage. This allows the application to use its sandbox
without weakening system-wide security.

The Linux installer does not create this profile automatically. On Ubuntu 24.04
or another Debian-family system using AppArmor, an administrator can apply the
following tested workaround.

1. Create the profile:

   ```bash
   sudo nano /etc/apparmor.d/nine-appimage
   ```

2. Add the configuration, adjusting the path and application version if needed:

   ```text
   abi <abi/4.0>,
   include <tunables/global>

   profile nine-appimage /home/*/Applications/Nine/Nine-*.AppImage flags=(unconfined) {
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
