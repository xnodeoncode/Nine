# Nine. - Third-Party Licensing Notices

**Application Version:** v1.2.2  
**Database Schema Version:** v1.2.0  
**Last Updated:** 2026-12-18
**Last Dependency Review:** 2026-12-18

## Contents

- [Purpose and Scope](#purpose-and-scope)
- [Nine License](#nine-license)
- [Runtime Components](#runtime-components)
- [Native and Data Components](#native-and-data-components)
- [Desktop Runtime](#desktop-runtime)
- [QuestPDF](#questpdf)
- [Front-End Assets](#front-end-assets)
- [Build-Only and Design-Time Components](#build-only-and-design-time-components)
- [Included License Files](#included-license-files)
- [Release Review](#release-review)

## Purpose and Scope

Nine is distributed with third-party software and may contain components licensed
separately from Nine. This notice identifies the major shipped components and
points to the license texts included with the application.

This notice is informational and is not legal advice. Review the license supplied
with each component and obtain legal guidance when required. Dependency licenses
were reviewed using package metadata, bundled license files, and the resolved
application dependency graph.

The versioned application artifacts are the source of truth for a release. Verify
this notice whenever dependencies, the .NET SDK/runtime, Electron, electron-builder,
front-end libraries, or native components change.

## Nine License

Nine is licensed under the
[MIT License](https://github.com/xnodeoncode/Nine/blob/main/LICENSE). That license
does not replace the licenses of third-party components distributed with Nine.

## Runtime Components

The following major components are shipped in the application dependency graph.
Some package names are grouped where the packages share one license and have the
same release version.

| Component | Version | License | Use |
| --- | --- | --- | --- |
| .NET runtime and ASP.NET Core | .NET 10 | MIT | Application runtime and web host |
| Microsoft.AspNetCore.Identity.EntityFrameworkCore | 10.0.16 | MIT | Accounts and authentication |
| Microsoft.AspNetCore.Diagnostics.EntityFrameworkCore | 10.0.16 | MIT | Development and EF diagnostics |
| Microsoft.AspNetCore.Components.Web | 10.0.16 | MIT | Blazor components |
| Microsoft.AspNetCore.SignalR.Client | 10.0.16 | MIT | Real-time client communication |
| Microsoft.EntityFrameworkCore | 10.0.16 | MIT | Data access |
| Microsoft.EntityFrameworkCore.Sqlite | 10.0.16 | MIT | SQLite provider |
| Microsoft.Data.Sqlite.Core | 10.0.16 | MIT | SQLite integration |
| Microsoft.Extensions.Logging.Abstractions | 10.0.16 | MIT | Logging abstractions |
| Microsoft.Extensions.Options | 10.0.16 | MIT | Configuration options |
| System.Security.Cryptography.ProtectedData | 9.0.0 | MIT | Windows DPAPI integration |
| System.Security.Cryptography.Pkcs | 9.0.21 | MIT | Cryptographic package support |
| ElectronNET.Core | 0.4.1 | MIT | Desktop hosting integration |
| ElectronNET.Core.AspNet | 0.4.1 | MIT | ASP.NET Core desktop integration |
| ElectronNET.Core.API | 0.4.1 | MIT | Electron host API |
| SocketIOClient and SocketIO serializers | 3.1.2 | MIT | Electron host/application communication |
| Newtonsoft.Json | 13.0.3 | MIT | JSON serialization |
| SendGrid | 9.29.3 | MIT | Provider library included; currently not used by an active workflow |
| Twilio | 7.14.0 | MIT | Provider library included; currently not used by an active workflow |
| starkbank-ecdsa | 1.3.3 | MIT | SendGrid dependency |
| QuestPDF | 2025.12.1 | QuestPDF license terms | PDF generation |

The resolved dependency graph also includes Microsoft support packages and
standard framework components. Their copyright and third-party notices are
included with the .NET runtime notices distributed with Nine.

## Native and Data Components

| Component | Version | License | Use |
| --- | --- | --- | --- |
| SQLitePCLRaw.bundle_e_sqlcipher | 2.1.11 | Apache-2.0 | SQLite/SQLCipher binding bundle |
| SQLitePCLRaw.bundle_e_sqlite3 | 2.1.11 | Apache-2.0 | SQLite binding bundle |
| SQLitePCLRaw core/provider packages | 2.1.11 | Apache-2.0 | Native database binding providers |
| SQLitePCLRaw.lib.e_sqlcipher | 2.1.11 | BSD-style SQLCipher terms | Native SQLCipher build |
| SQLitePCLRaw.lib.e_sqlite3 | 3.53.4.1-pre1 | SQLite Public Domain | Patched native SQLite build |

### SQLCipher

`SQLitePCLRaw.bundle_e_sqlcipher` includes native SQLCipher builds. The SQLCipher
Community Edition is distributed under BSD-style license terms that require its
copyright notice and license text to accompany binary distributions. Nine includes
the SQLCipher license text with the packaged notices.

### SQLite

SQLite is in the public domain. The managed binding packages from SQLitePCLRaw are
Apache-2.0 licensed; that package license is separate from SQLite's public-domain
status.

The native SQLite package override is documented in the
[Security Advisory](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Security-Advisory.md).

## Desktop Runtime

Nine uses ElectronNET.Core to host the .NET application in Electron.

| Component | Version | License | Use |
| --- | --- | --- | --- |
| Electron | 30.4.0 | MIT | Desktop application runtime |
| electron-builder | 26.0 | MIT | Build-time packaging tool |

Electron bundles Chromium and additional components under multiple licenses,
including BSD-style and other compatible notices. Electron's packaged distributions
include:

- `LICENSE.electron.txt`
- `LICENSES.chromium.html`
- Additional license material supplied with the Electron and Chromium builds

These notices apply to the Electron-based Windows and Linux desktop artifacts.
electron-builder creates the distributable packages but is not a runtime component
of Nine.

## QuestPDF

Nine uses QuestPDF to generate documents, including leases, renewals, invoices,
payment receipts, inspections, checklists, and financial reports.

QuestPDF is not covered by Nine's MIT License and is distributed under its own
license terms. Users and organizations are responsible for confirming that their
use is permitted by the applicable QuestPDF license.

Refer to the license included with the shipped package and the current vendor
resources:

- [QuestPDF Community License](https://www.questpdf.com/license/community.html)
- [QuestPDF License Selection Guide](https://www.questpdf.com/license/guide.html)
- [QuestPDF Pricing and FAQ](https://www.questpdf.com/pricing.html)

QuestPDF includes additional native and font components. Their notices are stored
under `4-Nine/wwwroot/licenses/questpdf/` and installed with the application.

## Front-End Assets

The front-end libraries are restored locally through LibMan and are bundled with
Nine. They are not fetched from a CDN while users run the application.

| Component | Version | License | Source |
| --- | --- | --- | --- |
| Bootstrap | 5.3.9 | MIT | Bundled locally through LibMan |
| Bootstrap Icons | 1.13.2 | MIT | Bundled locally through LibMan |

The package versions are declared in `4-Nine/libman.json`.

## Build-Only and Design-Time Components

Some dependencies appear in the resolved NuGet graph because they support
compilation, migrations, source generation, or tests. They are not necessarily
shipped as Nine runtime features.

Examples include:

| Component | Version | License | Scope |
| --- | --- | --- | --- |
| Microsoft.EntityFrameworkCore.Design | 10.0.16 | MIT | Design-time EF tooling |
| Microsoft.EntityFrameworkCore.Tools | 10.0.16 | MIT | Design-time EF tooling |
| Humanizer.Core | 2.14.1 | MIT | EF design-time dependency |
| Mono.TextTemplating | 3.0.0 | MIT | EF design-time dependency |
| electron-builder | 26.0 | MIT | Desktop packaging |

Test-only dependencies such as xUnit, bUnit, Moq, AngleSharp, coverlet, and
Microsoft.NET.Test.Sdk are not represented as user-facing runtime components.

## Included License Files

License and notice files are stored in
`4-Nine/wwwroot/licenses/` and included with packaged releases. They are also
available from Nine's **Third-Party Licenses** page without an internet
connection.

The collection includes:

- Nine's MIT License
- .NET and ASP.NET Core license and third-party notices
- SQLCipher, SQLite, and SQLitePCLRaw notices
- ElectronNET, SocketIOClient, Newtonsoft.Json, SendGrid, and Twilio notices
- Bootstrap and Bootstrap Icons licenses
- QuestPDF and bundled native/component notices

Electron and Chromium root license files are included in the desktop distribution's
installation folder.

## Release Review

Before publishing a release:

1. Resolve the application dependency graph.
2. Confirm direct and transitive component versions.
3. Confirm the .NET runtime version included in packaged artifacts.
4. Confirm Electron and electron-builder versions.
5. Confirm LibMan package versions and bundled files.
6. Compare `4-Nine/wwwroot/licenses/` with the component list.
7. Review changed package and native-component license terms.
8. Review current QuestPDF eligibility and package terms.
9. Update the **Third-Party Licenses** application page.
10. Verify the updated notice is included in release artifacts.

---

**This notice is informational and is not legal advice.**

**Start with Nine.** <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/house.svg" width="16" height="16" alt="">
