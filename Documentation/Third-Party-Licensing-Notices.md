# Nine. - Third-Party Licensing Notices

**Version:** 1.2.1  
**Last Updated:** November 27, 2026

---

Nine is licensed under the [MIT License](../LICENSE). Nine may use some third-party software that is licensed separately. This document lists those components and their licenses so that people who install, operate, or redistribute Nine can review the terms that apply to them.

> This document is informational and is not legal advice. License details were taken from package metadata in the local NuGet cache and from the vendors' published terms at the time of writing. Re-check them when dependencies are upgraded.

_Last reviewed: 2026-11-12 (Nine dependency versions as listed below)._

---

## QuestPDF

Nine uses **QuestPDF** to generate its PDF documents (leases, lease renewals, invoices, payment receipts, inspections, checklists, and financial reports).

### Eligibility summary

The QuestPDF Community License is free for:

- Individuals and organizations with annual gross revenue under **USD 1,000,000** (measured across entities under common control).
- Charitable organizations and qualifying academic institutions.
- Open-source projects distributed under an OSI-approved license.

A **paid license is required** for:

- Organizations above the revenue threshold.
- Government and public-sector organizations (other than qualifying academic institutions).
- Publicly traded companies.

Eligibility is self-certified by the user. See the vendor's current terms:

- Community License: <https://www.questpdf.com/license/community.html>
- License Selection Guide: <https://www.questpdf.com/license/guide.html>
- Pricing and FAQ: <https://www.questpdf.com/pricing.html>

### Which terms apply to the bundled version

The QuestPDF license published with a given release governs that release. The package metadata for `QuestPDF 2025.12.1` (file `PackageLicense.md` inside the NuGet package) presents a "Community MIT License" with the same USD 1M small-business / open-source / non-profit selection guide. The vendor's website now publishes a newer Community License that describes itself as a source-available commercial license. When upgrading QuestPDF, read the license shipped with the new version before upgrading.

---

## Runtime Dependencies (shipped with Nine)

Licenses below were read from each package's `.nuspec` in the NuGet cache unless noted.

| Component                                            | Version       | License    | Notes                                                       |
| ---------------------------------------------------- | ------------- | ---------- | ----------------------------------------------------------- |
| Microsoft.AspNetCore.Identity.EntityFrameworkCore    | 10.0.1        | MIT        | Authentication / user management                            |
| Microsoft.AspNetCore.Diagnostics.EntityFrameworkCore | 10.0.1        | MIT        |                                                             |
| Microsoft.AspNetCore.Components.Web                  | 10.0.1        | MIT        | Blazor components                                           |
| Microsoft.AspNetCore.SignalR.Client                  | 10.0.1        | MIT        |                                                             |
| Microsoft.EntityFrameworkCore                        | 10.0.1        | MIT        |                                                             |
| Microsoft.EntityFrameworkCore.Sqlite                 | 10.0.1        | MIT        |                                                             |
| Microsoft.Data.Sqlite.Core                           | 10.0.9        | MIT        |                                                             |
| Microsoft.Extensions.Logging.Abstractions            | 10.0.1        | MIT        |                                                             |
| Microsoft.Extensions.Options                         | 10.0.1        | MIT        |                                                             |
| System.Security.Cryptography.ProtectedData           | 9.0.0         | MIT        |                                                             |
| System.Security.Cryptography.Pkcs                    | 9.0.21        | MIT        |                                                             |
| SQLitePCLRaw.bundle_e_sqlcipher                      | 2.1.11        | Apache-2.0 | SourceGear. Bundles native SQLCipher builds (see below)     |
| SQLitePCLRaw.lib.e_sqlite3                           | 3.53.4.1-pre1 | Apache-2.0 | SourceGear. SQLite core override for version 2.1.11         |
| SendGrid                                             | 9.29.3        | MIT        | Email delivery client                                       |
| Twilio                                               | 7.14.0        | MIT        | SMS client. License file at the project's GitHub repository |
| ElectronNET.Core / ElectronNET.Core.AspNet           | 0.4.1         | MIT        | Desktop host                                                |
| QuestPDF                                             | 2025.12.1     | See above  | **Action required — see QuestPDF section**                  |

### Transitive dependencies (pulled in by the packages above)

Found with `dotnet list Nine.sln package --include-transitive`; licenses read from each package's `.nuspec` (non-Microsoft packages only).

| Component                                                                                   | Version         | License    | Pulled in by                                       |
| ------------------------------------------------------------------------------------------- | --------------- | ---------- | -------------------------------------------------- |
| ElectronNET.Core.API                                                                        | 0.4.1           | MIT        | ElectronNET.Core                                   |
| SocketIOClient, SocketIO.Core, SocketIO.Serializer.Core, SocketIO.Serializer.SystemTextJson | 3.1.2           | MIT        | ElectronNET.Core (host/app communication)          |
| Newtonsoft.Json                                                                             | 13.0.1 / 13.0.3 | MIT        | SendGrid / Twilio / ElectronNET                    |
| starkbank-ecdsa                                                                             | 1.3.3           | MIT        | SendGrid                                           |
| SQLitePCLRaw.core, .provider.e_sqlcipher, .lib.e_sqlcipher                                  | 2.1.11          | Apache-2.0 | SQLitePCLRaw.bundle_e_sqlcipher                    |
| SQLitePCLRaw.bundle_e_sqlite3, .provider.e_sqlite3, .lib.e_sqlite3                          | 2.1.11          | Apache-2.0 | Microsoft.EntityFrameworkCore.Sqlite               |
| Humanizer.Core                                                                              | 2.14.1          | MIT        | Microsoft.EntityFrameworkCore.Design (design-time) |
| Mono.TextTemplating                                                                         | 3.0.0           | MIT        | Microsoft.EntityFrameworkCore.Design (design-time) |

### SQLCipher (database encryption)

`SQLitePCLRaw.bundle_e_sqlcipher` includes `SQLitePCLRaw.lib.e_sqlcipher`, which contains platform-specific native builds of **SQLCipher**. The NuGet package notes these are unofficial, unsupported builds. SQLCipher Community Edition is distributed by Zetetic under a BSD-style license that requires its copyright notice and license text to be reproduced in documentation or other materials supplied with binary distributions. **To do:** confirm the exact SQLCipher license text and add it to the notices that ship with binary packages.

### Electron (desktop builds)

The desktop build uses ElectronNET.Core to host the application in **Electron** (`ElectronVersion` 30.4.0, `ElectronBuilderVersion` 26.0 in `4-Nine/Nine.csproj`). Electron and electron-builder are MIT licensed. Electron bundles **Chromium** and other third-party components under their own licenses (primarily BSD-style, plus others); these license texts are included in the Electron distribution as `LICENSES.chromium.html` and `LICENSE`. Packaged desktop builds (AppImage, Flatpak, installers) should keep these files.

### .NET runtime

Nine targets .NET 10. The .NET runtime and ASP.NET Core framework are MIT licensed (Microsoft / .NET Foundation).

---

## Front-End Assets

| Component       | Version | License | Source                                                                                                                      |
| --------------- | ------- | ------- | --------------------------------------------------------------------------------------------------------------------------- |
| Bootstrap       | 5.3.9   | MIT     | Bundled locally via LibMan and referenced by the app: `4-Nine/wwwroot/lib/bootstrap/css/` (license header in the CSS file)  |
| Bootstrap Icons | 1.13.1  | MIT     | Bundled locally via LibMan in `4-Nine/wwwroot/lib/bootstrap-icons` (CSS, woff, woff2 and the MIT `LICENSE`); no CDN request |

> **npm packages:** the repository has no `package.json` or lockfile, so there are no npm dependencies in the codebase itself. Front-end libraries are managed through LibMan (`libman.json`, cdnjs provider) and static files. The desktop build uses npm tooling (Electron, electron-builder) through ElectronNET.Core at build time; those are covered in the Electron section and are not listed by `dotnet list`.

---
