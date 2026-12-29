# Nine. - Third-Party Licensing Notices

**Application Version:** v1.3.0  
**Database Schema Version:** v1.3.0  
**Last Updated:** 2026-12-29  
**Last Dependency Review:** 2026-12-22

## Contents

- [Purpose and Scope](#purpose-and-scope)
- [Nine License](#nine-license)
- [Runtime Components](#runtime-components)
- [Native and Data Components](#native-and-data-components)
- [Desktop Runtime](#desktop-runtime)
- [QuestPDF](#questpdf)
- [Front-End Assets](#front-end-assets)
- [Build-Only and Design-Time Components](#build-only-and-design-time-components)
- [Resolved Package Inventory](#resolved-package-inventory)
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

| Component                                            | Version     | License                  | Use                                     |
| ---------------------------------------------------- | ----------- | ------------------------ | --------------------------------------- |
| .NET runtime and ASP.NET Core                        | .NET 11.0.x | MIT                      | Application runtime and web host        |
| Microsoft.AspNetCore.Identity.EntityFrameworkCore    | 11.0.1      | MIT                      | Accounts and authentication             |
| Microsoft.AspNetCore.Diagnostics.EntityFrameworkCore | 11.0.1      | MIT                      | Development and EF diagnostics          |
| Microsoft.AspNetCore.Components.Web                  | 11.0.1      | MIT                      | Blazor components                       |
| Microsoft.AspNetCore.SignalR.Client                  | 11.0.1      | MIT                      | Real-time client communication          |
| Microsoft.EntityFrameworkCore                        | 11.0.1      | MIT                      | Data access                             |
| Microsoft.EntityFrameworkCore.Sqlite                 | 11.0.1      | MIT                      | SQLite provider                         |
| Microsoft.Data.Sqlite.Core                           | 11.0.1      | MIT                      | SQLite integration                      |
| Microsoft.Extensions.DependencyModel                 | 11.0.1      | MIT                      | Runtime dependency metadata             |
| System.Security.Cryptography.ProtectedData           | 11.0.1      | MIT                      | Windows DPAPI integration               |
| ElectronNET.Core                                     | 0.7.0       | MIT                      | Desktop hosting integration             |
| ElectronNET.Core.AspNet                              | 0.7.0       | MIT                      | ASP.NET Core desktop integration        |
| ElectronNET.Core.API                                 | 0.7.0       | MIT                      | Electron host API                       |
| SocketIOClient and SocketIO serializers              | 3.1.2       | MIT                      | Electron host/application communication |
| QuestPDF                                             | 2026.9.2    | QuestPDF package license | PDF generation                          |

The resolved dependency graph also includes Microsoft support packages and
standard framework components. Their copyright and third-party notices are
included with the .NET runtime notices distributed with Nine.

## Native and Data Components

| Component                           | Version | License                   | Use                              |
| ----------------------------------- | ------- | ------------------------- | -------------------------------- |
| SQLitePCLRaw.bundle_e_sqlcipher     | 2.1.11  | Apache-2.0                | SQLite/SQLCipher binding bundle  |
| SQLitePCLRaw.bundle_e_sqlite3       | 3.0.5   | Apache-2.0                | SQLite binding bundle            |
| SQLitePCLRaw core/provider packages | 3.0.5   | Apache-2.0                | Managed native-provider bindings |
| SQLitePCLRaw.lib.e_sqlcipher        | 2.1.11  | BSD-style SQLCipher terms | Native SQLCipher build           |
| SQLite native package               | 3.53.4  | SQLite Public Domain      | Native standard SQLite build     |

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

| Component        | Version                     | License | Use                                           |
| ---------------- | --------------------------- | ------- | --------------------------------------------- |
| Electron         | 45.5.0                      | MIT     | Desktop application runtime                   |
| image-size       | 2.4.0                       | MIT     | Splash-screen image inspection                |
| semver           | 7.8.6                       | ISC     | Electron updater and tooling version handling |
| electron-builder | 26.11.x (currently 26.11.1) | MIT     | Build-time packaging tool                     |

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

| Component       | Version | License | Source                         |
| --------------- | ------- | ------- | ------------------------------ |
| Bootstrap       | 5.3.9   | MIT     | Bundled locally through LibMan |
| Bootstrap Icons | 1.13.2  | MIT     | Bundled locally through LibMan |

The package versions are declared in `4-Nine/libman.json`.

## Build-Only and Design-Time Components

Some dependencies appear in the resolved NuGet graph because they support
compilation, migrations, source generation, or tests. They are not necessarily
shipped as Nine runtime features.

Examples include:

| Component                            | Version | License    | Scope                           |
| ------------------------------------ | ------- | ---------- | ------------------------------- |
| Microsoft.EntityFrameworkCore.Design | 11.0.1  | MIT        | Design-time EF tooling          |
| Microsoft.EntityFrameworkCore.Tools  | 11.0.1  | MIT        | Design-time EF tooling          |
| Humanizer.Core                       | 3.0.10  | MIT        | EF design-time dependency       |
| Mono.TextTemplating                  | 3.0.0   | MIT        | EF design-time dependency       |
| TypeScript                           | 5.9.3   | Apache-2.0 | Generated Electron host tooling |
| ESLint                               | 10.17.0 | MIT        | Generated Electron host tooling |
| electron-builder                     | 26.11.x | MIT        | Desktop packaging               |

Test-only dependencies such as xUnit, bUnit, Moq, AngleSharp, coverlet, and
Microsoft.NET.Test.Sdk are not represented as user-facing runtime components.

## Resolved Package Inventory

The inventories below are generated from the resolved NuGet graph, the generated Electron host npm graph, and the isolated electron-builder install used for packaging. They include direct and transitive packages. Regenerate them after a build with:

```bash
python Tools/Licensing/generate-license-inventory.py \
  --markdown-output /tmp/nine-license-inventory.md \
  --text-output /tmp/nine-license-inventory.txt
```

To also copy every package-supplied license or notice into a review/staging directory:

```bash
python Tools/Licensing/generate-license-inventory.py \
  --license-staging-directory 4-Nine/wwwroot/licenses/resolved \
  --license-prefix resolved \
  --markdown-output /tmp/nine-license-inventory.md \
  --text-output /tmp/nine-license-inventory.txt
```

<!-- BEGIN GENERATED DEPENDENCY INVENTORY -->

Generated: 2026-12-22T18:58:56Z

### Resolved NuGet packages

| Package                                              | Version          | Relationship | License                                                         |
| ---------------------------------------------------- | ---------------- | ------------ | --------------------------------------------------------------- |
| ElectronNET.Core                                     | 0.7.0            | Direct       | MIT                                                             |
| ElectronNET.Core.API                                 | 0.7.0            | Transitive   | MIT                                                             |
| ElectronNET.Core.AspNet                              | 0.7.0            | Direct       | MIT                                                             |
| Humanizer.Core                                       | 3.0.10           | Transitive   | MIT                                                             |
| Microsoft.AspNetCore.App.Internal.Assets             | 11.0.0           | Direct       | MIT                                                             |
| Microsoft.AspNetCore.Diagnostics.EntityFrameworkCore | 11.0.1           | Direct       | MIT                                                             |
| Microsoft.AspNetCore.Http.Connections.Client         | 11.0.1           | Transitive   | MIT                                                             |
| Microsoft.AspNetCore.Identity.EntityFrameworkCore    | 11.0.1           | Direct       | MIT                                                             |
| Microsoft.AspNetCore.SignalR.Client                  | 11.0.1           | Transitive   | MIT                                                             |
| Microsoft.AspNetCore.SignalR.Client.Core             | 11.0.1           | Transitive   | MIT                                                             |
| Microsoft.Build.Framework                            | 18.9.6           | Transitive   | MIT                                                             |
| Microsoft.CodeAnalysis.Analyzers                     | 5.9.0-1.26328.17 | Transitive   | MIT                                                             |
| Microsoft.CodeAnalysis.Common                        | 5.9.0            | Transitive   | MIT                                                             |
| Microsoft.CodeAnalysis.CSharp                        | 5.9.0            | Transitive   | MIT                                                             |
| Microsoft.CodeAnalysis.CSharp.Workspaces             | 5.9.0            | Transitive   | MIT                                                             |
| Microsoft.CodeAnalysis.Workspaces.Common             | 5.9.0            | Transitive   | MIT                                                             |
| Microsoft.CodeAnalysis.Workspaces.MSBuild            | 5.9.0            | Transitive   | MIT                                                             |
| Microsoft.Data.Sqlite.Core                           | 11.0.1           | Direct       | MIT                                                             |
| Microsoft.EntityFrameworkCore                        | 11.0.1           | Transitive   | MIT                                                             |
| Microsoft.EntityFrameworkCore.Abstractions           | 11.0.1           | Transitive   | MIT                                                             |
| Microsoft.EntityFrameworkCore.Analyzers              | 11.0.1           | Transitive   | MIT                                                             |
| Microsoft.EntityFrameworkCore.Design                 | 11.0.1           | Direct       | MIT                                                             |
| Microsoft.EntityFrameworkCore.Relational             | 11.0.1           | Transitive   | MIT                                                             |
| Microsoft.EntityFrameworkCore.Sqlite                 | 11.0.1           | Direct       | MIT                                                             |
| Microsoft.EntityFrameworkCore.Sqlite.Core            | 11.0.1           | Transitive   | MIT                                                             |
| Microsoft.EntityFrameworkCore.Tools                  | 11.0.1           | Direct       | MIT                                                             |
| Microsoft.Extensions.DependencyModel                 | 11.0.1           | Transitive   | MIT                                                             |
| Microsoft.NET.StringTools                            | 18.9.6           | Transitive   | MIT                                                             |
| Microsoft.VisualStudio.SolutionPersistence           | 1.0.52           | Transitive   | MIT                                                             |
| Microsoft.Win32.SystemEvents                         | 8.0.0            | Transitive   | MIT                                                             |
| Mono.TextTemplating                                  | 3.0.0            | Transitive   | MIT                                                             |
| QuestPDF                                             | 2026.9.2         | Direct       | Package file: LICENSE.md [questpdf/QuestPDF-PackageLicense.txt] |
| SocketIO.Core                                        | 3.1.2            | Transitive   | MIT                                                             |
| SocketIO.Serializer.Core                             | 3.1.2            | Transitive   | MIT                                                             |
| SocketIO.Serializer.SystemTextJson                   | 3.1.2            | Transitive   | MIT                                                             |
| SocketIOClient                                       | 3.1.2            | Transitive   | MIT                                                             |
| SQLite                                               | 3.53.4           | Transitive   | Package file: LICENSE.txt [SQLite-LICENSE.txt]                  |
| SQLitePCLRaw.bundle_e_sqlcipher                      | 2.1.11           | Direct       | Apache-2.0                                                      |
| SQLitePCLRaw.bundle_e_sqlite3                        | 3.0.5            | Transitive   | Apache-2.0                                                      |
| SQLitePCLRaw.config.e_sqlite3                        | 3.0.5            | Transitive   | Apache-2.0                                                      |
| SQLitePCLRaw.core                                    | 3.0.5            | Transitive   | Apache-2.0                                                      |
| SQLitePCLRaw.lib.e_sqlcipher                         | 2.1.11           | Transitive   | Apache-2.0                                                      |
| SQLitePCLRaw.provider.e_sqlcipher                    | 2.1.11           | Transitive   | Apache-2.0                                                      |
| SQLitePCLRaw.provider.e_sqlite3                      | 3.0.5            | Transitive   | Apache-2.0                                                      |
| System.CodeDom                                       | 6.0.0            | Transitive   | MIT                                                             |
| System.Composition                                   | 10.0.1           | Transitive   | MIT                                                             |
| System.Composition.AttributedModel                   | 10.0.1           | Transitive   | MIT                                                             |
| System.Composition.Convention                        | 10.0.1           | Transitive   | MIT                                                             |
| System.Composition.Hosting                           | 10.0.1           | Transitive   | MIT                                                             |
| System.Composition.Runtime                           | 10.0.1           | Transitive   | MIT                                                             |
| System.Composition.TypedParts                        | 10.0.1           | Transitive   | MIT                                                             |
| System.Drawing.Common                                | 8.0.22           | Transitive   | MIT                                                             |
| System.Security.Cryptography.ProtectedData           | 11.0.1           | Transitive   | MIT                                                             |

### Resolved Electron host npm packages

| Package                               | Version | Scope           | License                                                                                          |
| ------------------------------------- | ------- | --------------- | ------------------------------------------------------------------------------------------------ |
| @cacheable/memory                     | 2.2.2   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/at_cacheable__memory/2.2.2/LICENSE]                            |
| @cacheable/utils                      | 2.5.2   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/at_cacheable__utils/2.5.2/LICENSE]                             |
| @electron-internal/extract-zip        | 1.0.11  | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/at_electron-internal__extract-zip/1.0.11/LICENSE]              |
| @electron/get                         | 5.1.1   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/at_electron__get/5.1.1/LICENSE]                                |
| @eslint-community/eslint-utils        | 4.10.1  | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/at_eslint-community__eslint-utils/4.10.1/LICENSE]              |
| @eslint-community/regexpp             | 4.12.4  | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/at_eslint-community__regexpp/4.12.4/LICENSE]                   |
| @eslint/config-array                  | 0.23.7  | Build/tooling   | Apache-2.0 [Tools/Licensing/Auditing/npm/at_eslint__config-array/0.23.7/LICENSE]                 |
| @eslint/config-helpers                | 0.7.0   | Build/tooling   | Apache-2.0 [Tools/Licensing/Auditing/npm/at_eslint__config-helpers/0.7.0/LICENSE]                |
| @eslint/core                          | 1.2.1   | Build/tooling   | Apache-2.0 [Tools/Licensing/Auditing/npm/at_eslint__core/1.2.1/LICENSE]                          |
| @eslint/object-schema                 | 3.0.5   | Build/tooling   | Apache-2.0 [Tools/Licensing/Auditing/npm/at_eslint__object-schema/3.0.5/LICENSE]                 |
| @eslint/plugin-kit                    | 0.7.3   | Build/tooling   | Apache-2.0 [Tools/Licensing/Auditing/npm/at_eslint__plugin-kit/0.7.3/LICENSE]                    |
| @humanfs/core                         | 0.19.2  | Build/tooling   | Apache-2.0 [Tools/Licensing/Auditing/npm/at_humanfs__core/0.19.2/LICENSE]                        |
| @humanfs/node                         | 0.16.8  | Build/tooling   | Apache-2.0 [Tools/Licensing/Auditing/npm/at_humanfs__node/0.16.8/LICENSE]                        |
| @humanfs/types                        | 0.15.0  | Build/tooling   | Apache-2.0                                                                                       |
| @humanwhocodes/module-importer        | 1.0.1   | Build/tooling   | Apache-2.0 [Tools/Licensing/Auditing/npm/at_humanwhocodes__module-importer/1.0.1/LICENSE]        |
| @humanwhocodes/retry                  | 0.4.3   | Build/tooling   | Apache-2.0 [Tools/Licensing/Auditing/npm/at_humanwhocodes__retry/0.4.3/LICENSE]                  |
| @isaacs/nonrecursive-glob-match       | 1.1.9   | Build/tooling   | BlueOak-1.0.0 [Tools/Licensing/Auditing/npm/at_isaacs__nonrecursive-glob-match/1.1.9/LICENSE.md] |
| @keyv/bigmap                          | 1.3.1   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/at_keyv__bigmap/1.3.1/LICENSE]                                 |
| @keyv/serialize                       | 1.1.1   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/at_keyv__serialize/1.1.1/LICENSE]                              |
| @types/estree                         | 1.0.11  | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/at_types__estree/1.0.11/LICENSE]                               |
| @types/json-schema                    | 7.0.15  | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/at_types__json-schema/7.0.15/LICENSE]                          |
| @types/node                           | 24.19.5 | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/at_types__node/24.19.5/LICENSE]                                |
| acorn                                 | 8.19.2  | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/acorn/8.19.2/LICENSE]                                          |
| acorn-jsx                             | 5.3.2   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/acorn-jsx/5.3.2/LICENSE]                                       |
| ajv                                   | 6.15.0  | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/ajv/6.15.0/LICENSE]                                            |
| balanced-match                        | 4.0.4   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/balanced-match/4.0.4/LICENSE.md]                               |
| brace-expansion                       | 5.1.6   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/brace-expansion/5.1.6/LICENSE]                                 |
| cacheable                             | 2.6.0   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/cacheable/2.6.0/LICENSE]                                       |
| cross-spawn                           | 7.1.2   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/cross-spawn/7.1.2/LICENSE]                                     |
| deep-is                               | 0.1.4   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/deep-is/0.1.4/LICENSE]                                         |
| env-paths                             | 3.0.0   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/env-paths/3.0.0/license]                                       |
| escape-string-regexp                  | 4.0.0   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/escape-string-regexp/4.0.0/license]                            |
| eslint                                | 10.17.0 | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/eslint/10.17.0/LICENSE]                                        |
| eslint-scope                          | 9.1.3   | Build/tooling   | BSD-2-Clause [Tools/Licensing/Auditing/npm/eslint-scope/9.1.3/LICENSE]                           |
| eslint-visitor-keys                   | 3.4.3   | Build/tooling   | Apache-2.0 [Tools/Licensing/Auditing/npm/eslint-visitor-keys/3.4.3/LICENSE]                      |
| eslint-visitor-keys                   | 5.0.1   | Build/tooling   | Apache-2.0 [Tools/Licensing/Auditing/npm/eslint-visitor-keys/5.0.1/LICENSE]                      |
| espree                                | 11.2.0  | Build/tooling   | BSD-2-Clause [Tools/Licensing/Auditing/npm/espree/11.2.0/LICENSE]                                |
| esquery                               | 1.7.0   | Build/tooling   | BSD-3-Clause [Tools/Licensing/Auditing/npm/esquery/1.7.0/license.txt]                            |
| estraverse                            | 5.3.0   | Build/tooling   | BSD-2-Clause [Tools/Licensing/Auditing/npm/estraverse/5.3.0/LICENSE.BSD]                         |
| esutils                               | 2.0.3   | Build/tooling   | BSD-2-Clause [Tools/Licensing/Auditing/npm/esutils/2.0.3/LICENSE.BSD]                            |
| fast-deep-equal                       | 3.1.3   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/fast-deep-equal/3.1.3/LICENSE]                                 |
| fast-json-stable-stringify            | 2.1.0   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/fast-json-stable-stringify/2.1.0/LICENSE]                      |
| fast-levenshtein                      | 2.0.6   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/fast-levenshtein/2.0.6/LICENSE.md]                             |
| file-entry-cache                      | 11.1.7  | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/file-entry-cache/11.1.7/LICENSE]                               |
| find-up                               | 5.0.0   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/find-up/5.0.0/license]                                         |
| flat-cache                            | 6.1.25  | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/flat-cache/6.1.25/LICENSE]                                     |
| flatted                               | 3.6.1   | Build/tooling   | ISC [Tools/Licensing/Auditing/npm/flatted/3.6.1/LICENSE]                                         |
| glob-parent                           | 6.0.2   | Build/tooling   | ISC [Tools/Licensing/Auditing/npm/glob-parent/6.0.2/LICENSE]                                     |
| hashery                               | 1.5.1   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/hashery/1.5.1/LICENSE]                                         |
| hashery                               | 3.0.6   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/hashery/3.0.6/LICENSE]                                         |
| hookified                             | 1.15.1  | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/hookified/1.15.1/LICENSE]                                      |
| hookified                             | 3.3.1   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/hookified/3.3.1/LICENSE]                                       |
| ignore                                | 5.3.2   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/ignore/5.3.2/LICENSE-MIT]                                      |
| imurmurhash                           | 0.1.4   | Build/tooling   | MIT                                                                                              |
| is-extglob                            | 2.1.1   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/is-extglob/2.1.1/LICENSE]                                      |
| is-glob                               | 4.0.3   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/is-glob/4.0.3/LICENSE]                                         |
| isexe                                 | 2.0.0   | Build/tooling   | ISC [Tools/Licensing/Auditing/npm/isexe/2.0.0/LICENSE]                                           |
| json-schema-traverse                  | 0.4.1   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/json-schema-traverse/0.4.1/LICENSE]                            |
| json-stable-stringify-without-jsonify | 1.0.1   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/json-stable-stringify-without-jsonify/1.0.1/LICENSE]           |
| keyv                                  | 5.6.0   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/keyv/5.6.0/LICENSE]                                            |
| levn                                  | 0.4.1   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/levn/0.4.1/LICENSE]                                            |
| locate-path                           | 6.0.0   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/locate-path/6.0.0/license]                                     |
| minimatch                             | 11.0.21 | Build/tooling   | BlueOak-1.0.0 [Tools/Licensing/Auditing/npm/minimatch/11.0.21/LICENSE.md]                        |
| natural-compare                       | 1.4.0   | Build/tooling   | MIT                                                                                              |
| optionator                            | 0.9.4   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/optionator/0.9.4/LICENSE]                                      |
| p-limit                               | 3.1.0   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/p-limit/3.1.0/license]                                         |
| p-locate                              | 5.0.0   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/p-locate/5.0.0/license]                                        |
| path-exists                           | 4.0.0   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/path-exists/4.0.0/license]                                     |
| path-key                              | 3.1.1   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/path-key/3.1.1/license]                                        |
| prelude-ls                            | 1.2.1   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/prelude-ls/1.2.1/LICENSE]                                      |
| progress                              | 2.0.3   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/progress/2.0.3/LICENSE]                                        |
| punycode                              | 2.3.1   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/punycode/2.3.1/LICENSE-MIT.txt]                                |
| qified                                | 0.13.4  | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/qified/0.13.4/LICENSE]                                         |
| shebang-command                       | 2.0.0   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/shebang-command/2.0.0/license]                                 |
| shebang-regex                         | 3.0.0   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/shebang-regex/3.0.0/license]                                   |
| sumchecker                            | 3.0.1   | Build/tooling   | Apache-2.0 [Tools/Licensing/Auditing/npm/sumchecker/3.0.1/LICENSE]                               |
| type-check                            | 0.4.0   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/type-check/0.4.0/LICENSE]                                      |
| typescript                            | 5.9.3   | Build/tooling   | Apache-2.0 [Tools/Licensing/Auditing/npm/typescript/5.9.3/LICENSE.txt]                           |
| undici                                | 7.30.5  | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/undici/7.30.5/LICENSE]                                         |
| undici-types                          | 7.24.6  | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/undici-types/7.24.6/LICENSE]                                   |
| uri-js                                | 4.4.1   | Build/tooling   | BSD-2-Clause [Tools/Licensing/Auditing/npm/uri-js/4.4.1/LICENSE]                                 |
| which                                 | 2.0.2   | Build/tooling   | ISC [Tools/Licensing/Auditing/npm/which/2.0.2/LICENSE]                                           |
| word-wrap                             | 1.2.5   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/word-wrap/1.2.5/LICENSE]                                       |
| yocto-queue                           | 0.1.0   | Build/tooling   | MIT [Tools/Licensing/Auditing/npm/yocto-queue/0.1.0/license]                                     |
| electron                              | 45.5.0  | Desktop runtime | MIT [Tools/Licensing/Auditing/npm/electron/45.5.0/LICENSE]                                       |
| @socket.io/component-emitter          | 3.1.2   | Runtime         | MIT [npm/at_socket.io__component-emitter/3.1.2/LICENSE]                                          |
| @types/cors                           | 2.8.19  | Runtime         | MIT [npm/at_types__cors/2.8.19/LICENSE]                                                          |
| @types/node                           | 22.20.8 | Runtime         | MIT [npm/at_types__node/22.20.8/LICENSE]                                                         |
| @types/ws                             | 8.18.2  | Runtime         | MIT [npm/at_types__ws/8.18.2/LICENSE]                                                            |
| accepts                               | 1.3.9   | Runtime         | MIT [npm/accepts/1.3.9/LICENSE]                                                                  |
| argparse                              | 2.0.1   | Runtime         | Python-2.0 [npm/argparse/2.0.1/LICENSE]                                                          |
| builder-util-runtime                  | 9.7.0   | Runtime         | MIT [npm/builder-util-runtime/9.7.0/LICENSE]                                                     |
| cookie                                | 0.7.2   | Runtime         | MIT [npm/cookie/0.7.2/LICENSE]                                                                   |
| cors                                  | 2.8.6   | Runtime         | MIT [npm/cors/2.8.6/LICENSE]                                                                     |
| dasherize                             | 2.0.0   | Runtime         | MIT [npm/dasherize/2.0.0/LICENSE]                                                                |
| debug                                 | 4.4.3   | Runtime         | MIT [npm/debug/4.4.3/LICENSE]                                                                    |
| electron-updater                      | 6.8.11  | Runtime         | MIT [npm/electron-updater/6.8.11/LICENSE]                                                        |
| engine.io                             | 6.6.13  | Runtime         | MIT [npm/engine.io/6.6.13/LICENSE]                                                               |
| engine.io-parser                      | 5.2.3   | Runtime         | MIT [npm/engine.io-parser/5.2.3/LICENSE]                                                         |
| fs-extra                              | 10.1.0  | Runtime         | MIT [npm/fs-extra/10.1.0/LICENSE]                                                                |
| graceful-fs                           | 4.2.12  | Runtime         | BlueOak-1.0.0 [npm/graceful-fs/4.2.12/LICENSE.md]                                                |
| image-size                            | 2.4.0   | Runtime         | MIT [npm/image-size/2.4.0/LICENSE]                                                               |
| js-yaml                               | 4.3.3   | Runtime         | MIT [npm/js-yaml/4.3.3/LICENSE]                                                                  |
| jsonfile                              | 6.2.1   | Runtime         | MIT [npm/jsonfile/6.2.1/LICENSE]                                                                 |
| lazy-val                              | 1.0.5   | Runtime         | MIT                                                                                              |
| lodash.escaperegexp                   | 4.1.2   | Runtime         | MIT [npm/lodash.escaperegexp/4.1.2/LICENSE]                                                      |
| lodash.isequal                        | 4.5.0   | Runtime         | MIT [npm/lodash.isequal/4.5.0/LICENSE]                                                           |
| mime-db                               | 1.52.0  | Runtime         | MIT [npm/mime-db/1.52.0/LICENSE]                                                                 |
| mime-types                            | 2.1.35  | Runtime         | MIT [npm/mime-types/2.1.35/LICENSE]                                                              |
| ms                                    | 2.1.3   | Runtime         | MIT [npm/ms/2.1.3/license.md]                                                                    |
| negotiator                            | 0.6.5   | Runtime         | MIT [npm/negotiator/0.6.5/LICENSE]                                                               |
| object-assign                         | 4.1.1   | Runtime         | MIT [npm/object-assign/4.1.1/license]                                                            |
| sax                                   | 1.8.1   | Runtime         | BlueOak-1.0.0 [npm/sax/1.8.1/LICENSE.md]                                                         |
| semver                                | 7.8.6   | Runtime         | ISC [npm/semver/7.8.6/LICENSE]                                                                   |
| socket.io                             | 4.8.4   | Runtime         | MIT [npm/socket.io/4.8.4/LICENSE]                                                                |
| socket.io-adapter                     | 2.5.9   | Runtime         | MIT [npm/socket.io-adapter/2.5.9/LICENSE]                                                        |
| socket.io-parser                      | 4.2.8   | Runtime         | MIT [npm/socket.io-parser/4.2.8/LICENSE]                                                         |
| tiny-typed-emitter                    | 2.1.0   | Runtime         | MIT [npm/tiny-typed-emitter/2.1.0/LICENSE]                                                       |
| undici-types                          | 6.21.0  | Runtime         | MIT [npm/undici-types/6.21.0/LICENSE]                                                            |
| universalify                          | 2.0.1   | Runtime         | MIT [npm/universalify/2.0.1/LICENSE]                                                             |
| vary                                  | 1.1.2   | Runtime         | MIT [npm/vary/1.1.2/LICENSE]                                                                     |
| ws                                    | 8.23.4  | Runtime         | MIT [npm/ws/8.23.4/LICENSE]                                                                      |

### Resolved electron-builder npm packages

| Package                           | Version        | Scope             | License                                                                                |
| --------------------------------- | -------------- | ----------------- | -------------------------------------------------------------------------------------- |
| 7zip-bin                          | 5.2.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/7zip-bin/5.2.0/LICENSE.txt]                          |
| @develar/schema-utils             | 2.6.5          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/at_develar__schema-utils/2.6.5/LICENSE]              |
| @electron/asar                    | 3.4.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/at_electron__asar/3.4.1/LICENSE.md]                  |
| @electron/fuses                   | 1.8.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/at_electron__fuses/1.8.0/LICENSE]                    |
| @electron/get                     | 3.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/at_electron__get/3.1.0/LICENSE]                      |
| @electron/notarize                | 2.5.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/at_electron__notarize/2.5.0/LICENSE]                 |
| @electron/osx-sign                | 1.3.3          | Packaging tooling | BSD-2-Clause [Tools/Licensing/Auditing/npm/at_electron__osx-sign/1.3.3/LICENSE]        |
| @electron/rebuild                 | 4.0.3          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/at_electron__rebuild/4.0.3/LICENSE]                  |
| @electron/universal               | 2.0.3          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/at_electron__universal/2.0.3/LICENSE]                |
| @electron/windows-sign            | 1.2.2          | Packaging tooling | BSD-2-Clause [Tools/Licensing/Auditing/npm/at_electron__windows-sign/1.2.2/LICENSE]    |
| @isaacs/cliui                     | 8.0.2          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/at_isaacs__cliui/8.0.2/LICENSE.txt]                  |
| @isaacs/fs-minipass               | 4.0.1          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/at_isaacs__fs-minipass/4.0.1/LICENSE]                |
| @malept/cross-spawn-promise       | 2.0.0          | Packaging tooling | Apache-2.0 [Tools/Licensing/Auditing/npm/at_malept__cross-spawn-promise/2.0.0/LICENSE] |
| @malept/flatpak-bundler           | 0.4.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/at_malept__flatpak-bundler/0.4.0/LICENSE]            |
| @npmcli/agent                     | 3.0.0          | Packaging tooling | ISC                                                                                    |
| @npmcli/fs                        | 4.0.0          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/at_npmcli__fs/4.0.0/LICENSE.md]                      |
| @pkgjs/parseargs                  | 0.11.0         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/at_pkgjs__parseargs/0.11.0/LICENSE]                  |
| @sindresorhus/is                  | 4.6.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/at_sindresorhus__is/4.6.0/license]                   |
| @szmarczak/http-timer             | 4.0.6          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/at_szmarczak__http-timer/4.0.6/LICENSE]              |
| @types/cacheable-request          | 6.0.3          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/at_types__cacheable-request/6.0.3/LICENSE]           |
| @types/debug                      | 4.1.13         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/at_types__debug/4.1.13/LICENSE]                      |
| @types/fs-extra                   | 9.0.13         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/at_types__fs-extra/9.0.13/LICENSE]                   |
| @types/http-cache-semantics       | 4.2.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/at_types__http-cache-semantics/4.2.0/LICENSE]        |
| @types/keyv                       | 3.1.4          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/at_types__keyv/3.1.4/LICENSE]                        |
| @types/ms                         | 2.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/at_types__ms/2.1.0/LICENSE]                          |
| @types/node                       | 26.6.12        | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/at_types__node/26.6.12/LICENSE]                      |
| @types/responselike               | 1.0.3          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/at_types__responselike/1.0.3/LICENSE]                |
| @xmldom/xmldom                    | 0.8.15         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/at_xmldom__xmldom/0.8.15/LICENSE]                    |
| abbrev                            | 3.0.1          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/abbrev/3.0.1/LICENSE]                                |
| agent-base                        | 7.1.4          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/agent-base/7.1.4/LICENSE]                            |
| ajv                               | 6.15.0         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/ajv/6.15.0/LICENSE]                                  |
| ajv-keywords                      | 3.5.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/ajv-keywords/3.5.2/LICENSE]                          |
| ansi-regex                        | 5.0.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/ansi-regex/5.0.1/license]                            |
| ansi-regex                        | 6.6.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/ansi-regex/6.6.0/license]                            |
| ansi-styles                       | 4.3.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/ansi-styles/4.3.0/license]                           |
| ansi-styles                       | 6.2.3          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/ansi-styles/6.2.3/license]                           |
| app-builder-bin                   | 5.0.0-alpha.12 | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/app-builder-bin/5.0.0-alpha.12/LICENSE]              |
| app-builder-lib                   | 26.11.1        | Packaging tooling | MIT                                                                                    |
| argparse                          | 2.0.1          | Packaging tooling | Python-2.0 [Tools/Licensing/Auditing/npm/argparse/2.0.1/LICENSE]                       |
| async                             | 3.2.6          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/async/3.2.6/LICENSE]                                 |
| async-exit-hook                   | 2.0.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/async-exit-hook/2.0.1/license]                       |
| asynckit                          | 0.4.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/asynckit/0.4.0/LICENSE]                              |
| at-least-node                     | 1.0.0          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/at-least-node/1.0.0/LICENSE]                         |
| balanced-match                    | 1.0.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/balanced-match/1.0.2/LICENSE.md]                     |
| balanced-match                    | 4.0.4          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/balanced-match/4.0.4/LICENSE.md]                     |
| base64-js                         | 1.5.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/base64-js/1.5.1/LICENSE]                             |
| bl                                | 4.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/bl/4.1.0/LICENSE.md]                                 |
| bluebird                          | 3.7.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/bluebird/3.7.2/LICENSE]                              |
| boolean                           | 3.2.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/boolean/3.2.0/LICENSE.txt]                           |
| brace-expansion                   | 1.1.22         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/brace-expansion/1.1.22/LICENSE]                      |
| brace-expansion                   | 2.1.8          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/brace-expansion/2.1.8/LICENSE]                       |
| brace-expansion                   | 5.1.6          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/brace-expansion/5.1.6/LICENSE]                       |
| buffer                            | 5.7.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/buffer/5.7.1/LICENSE]                                |
| buffer-from                       | 1.1.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/buffer-from/1.1.2/LICENSE]                           |
| builder-util                      | 26.11.1        | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/builder-util/26.11.1/LICENSE]                        |
| builder-util-runtime              | 9.6.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/builder-util-runtime/9.6.1/LICENSE]                  |
| cacache                           | 19.0.1         | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/cacache/19.0.1/LICENSE.md]                           |
| cacheable-lookup                  | 5.0.4          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/cacheable-lookup/5.0.4/LICENSE]                      |
| cacheable-request                 | 7.0.4          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/cacheable-request/7.0.4/LICENSE]                     |
| call-bind-apply-helpers           | 1.0.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/call-bind-apply-helpers/1.0.2/LICENSE]               |
| chalk                             | 4.1.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/chalk/4.1.2/license]                                 |
| chownr                            | 3.0.0          | Packaging tooling | BlueOak-1.0.0 [Tools/Licensing/Auditing/npm/chownr/3.0.0/LICENSE.md]                   |
| chromium-pickle-js                | 0.2.0          | Packaging tooling | MIT                                                                                    |
| ci-info                           | 4.3.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/ci-info/4.3.1/LICENSE]                               |
| ci-info                           | 4.5.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/ci-info/4.5.0/LICENSE]                               |
| cli-cursor                        | 3.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/cli-cursor/3.1.0/license]                            |
| cli-spinners                      | 2.9.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/cli-spinners/2.9.2/license]                          |
| cliui                             | 8.0.1          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/cliui/8.0.1/LICENSE.txt]                             |
| clone                             | 1.0.4          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/clone/1.0.4/LICENSE]                                 |
| clone-response                    | 1.0.3          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/clone-response/1.0.3/LICENSE]                        |
| color-convert                     | 2.0.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/color-convert/2.0.1/LICENSE]                         |
| color-name                        | 1.1.4          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/color-name/1.1.4/LICENSE]                            |
| combined-stream                   | 1.0.8          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/combined-stream/1.0.8/License]                       |
| commander                         | 5.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/commander/5.1.0/LICENSE]                             |
| commander                         | 9.5.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/commander/9.5.0/LICENSE]                             |
| compare-version                   | 0.1.2          | Packaging tooling | MIT                                                                                    |
| concat-map                        | 0.0.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/concat-map/0.0.1/LICENSE]                            |
| content-type                      | 2.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/content-type/2.1.0/LICENSE]                          |
| core-util-is                      | 1.0.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/core-util-is/1.0.2/LICENSE]                          |
| cross-dirname                     | 0.1.0          | Packaging tooling | MIT                                                                                    |
| cross-spawn                       | 7.1.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/cross-spawn/7.1.2/LICENSE]                           |
| debug                             | 4.4.3          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/debug/4.4.3/LICENSE]                                 |
| decompress-response               | 6.0.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/decompress-response/6.0.0/license]                   |
| defaults                          | 1.0.4          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/defaults/1.0.4/LICENSE]                              |
| defer-to-connect                  | 2.0.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/defer-to-connect/2.0.1/LICENSE]                      |
| define-data-property              | 1.1.4          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/define-data-property/1.1.4/LICENSE]                  |
| define-properties                 | 1.2.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/define-properties/1.2.1/LICENSE]                     |
| delayed-stream                    | 1.0.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/delayed-stream/1.0.0/License]                        |
| detect-libc                       | 2.1.2          | Packaging tooling | Apache-2.0 [Tools/Licensing/Auditing/npm/detect-libc/2.1.2/LICENSE]                    |
| detect-node                       | 2.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/detect-node/2.1.0/LICENSE]                           |
| dir-compare                       | 4.2.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/dir-compare/4.2.0/LICENSE]                           |
| dmg-builder                       | 26.11.1        | Packaging tooling | MIT                                                                                    |
| dotenv                            | 16.6.1         | Packaging tooling | BSD-2-Clause [Tools/Licensing/Auditing/npm/dotenv/16.6.1/LICENSE]                      |
| dotenv-expand                     | 11.0.7         | Packaging tooling | BSD-2-Clause [Tools/Licensing/Auditing/npm/dotenv-expand/11.0.7/LICENSE]               |
| dunder-proto                      | 1.0.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/dunder-proto/1.0.1/LICENSE]                          |
| duplexer2                         | 0.1.4          | Packaging tooling | BSD-3-Clause [Tools/Licensing/Auditing/npm/duplexer2/0.1.4/LICENSE.md]                 |
| eastasianwidth                    | 0.2.0          | Packaging tooling | MIT                                                                                    |
| ejs                               | 3.1.10         | Packaging tooling | Apache-2.0 [Tools/Licensing/Auditing/npm/ejs/3.1.10/LICENSE]                           |
| electron-builder                  | 26.11.1        | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/electron-builder/26.11.1/LICENSE]                    |
| electron-builder-squirrel-windows | 26.11.1        | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/electron-builder-squirrel-windows/26.11.1/LICENSE]   |
| electron-publish                  | 26.11.1        | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/electron-publish/26.11.1/LICENSE]                    |
| electron-winstaller               | 5.4.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/electron-winstaller/5.4.0/LICENSE]                   |
| emoji-regex                       | 8.0.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/emoji-regex/8.0.0/LICENSE-MIT.txt]                   |
| emoji-regex                       | 9.2.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/emoji-regex/9.2.2/LICENSE-MIT.txt]                   |
| encoding                          | 0.1.14         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/encoding/0.1.14/LICENSE]                             |
| end-of-stream                     | 1.4.5          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/end-of-stream/1.4.5/LICENSE]                         |
| env-paths                         | 2.2.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/env-paths/2.2.1/license]                             |
| err-code                          | 2.0.3          | Packaging tooling | MIT                                                                                    |
| es-define-property                | 1.0.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/es-define-property/1.0.1/LICENSE]                    |
| es-errors                         | 1.3.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/es-errors/1.3.0/LICENSE]                             |
| es-object-atoms                   | 1.1.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/es-object-atoms/1.1.2/LICENSE]                       |
| es-set-tostringtag                | 2.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/es-set-tostringtag/2.1.0/LICENSE]                    |
| es6-error                         | 4.1.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/es6-error/4.1.1/LICENSE.md]                          |
| escalade                          | 3.2.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/escalade/3.2.0/license]                              |
| escape-string-regexp              | 4.0.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/escape-string-regexp/4.0.0/license]                  |
| exponential-backoff               | 3.1.3          | Packaging tooling | Apache-2.0 [Tools/Licensing/Auditing/npm/exponential-backoff/3.1.3/LICENSE]            |
| fast-deep-equal                   | 3.1.3          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/fast-deep-equal/3.1.3/LICENSE]                       |
| fast-json-stable-stringify        | 2.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/fast-json-stable-stringify/2.1.0/LICENSE]            |
| fdir                              | 6.5.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/fdir/6.5.0/LICENSE]                                  |
| filelist                          | 1.0.6          | Packaging tooling | Apache-2.0                                                                             |
| foreground-child                  | 3.3.1          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/foreground-child/3.3.1/LICENSE]                      |
| form-data                         | 4.0.7          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/form-data/4.0.7/License]                             |
| fs-extra                          | 10.1.0         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/fs-extra/10.1.0/LICENSE]                             |
| fs-extra                          | 11.3.1         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/fs-extra/11.3.1/LICENSE]                             |
| fs-extra                          | 11.4.1         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/fs-extra/11.4.1/LICENSE]                             |
| fs-extra                          | 7.0.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/fs-extra/7.0.1/LICENSE]                              |
| fs-extra                          | 8.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/fs-extra/8.1.0/LICENSE]                              |
| fs-extra                          | 9.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/fs-extra/9.1.0/LICENSE]                              |
| fs-minipass                       | 3.0.3          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/fs-minipass/3.0.3/LICENSE]                           |
| fs.realpath                       | 1.0.0          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/fs.realpath/1.0.0/LICENSE]                           |
| function-bind                     | 1.1.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/function-bind/1.1.2/LICENSE]                         |
| get-caller-file                   | 2.0.5          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/get-caller-file/2.0.5/LICENSE.md]                    |
| get-intrinsic                     | 1.3.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/get-intrinsic/1.3.0/LICENSE]                         |
| get-proto                         | 1.0.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/get-proto/1.0.1/LICENSE]                             |
| get-stream                        | 5.2.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/get-stream/5.2.0/license]                            |
| glob                              | 10.5.0         | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/glob/10.5.0/LICENSE]                                 |
| glob                              | 7.2.3          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/glob/7.2.3/LICENSE]                                  |
| global-agent                      | 3.0.0          | Packaging tooling | BSD-3-Clause [Tools/Licensing/Auditing/npm/global-agent/3.0.0/LICENSE]                 |
| globalthis                        | 1.0.4          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/globalthis/1.0.4/LICENSE]                            |
| gopd                              | 1.2.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/gopd/1.2.0/LICENSE]                                  |
| got                               | 11.8.6         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/got/11.8.6/license]                                  |
| graceful-fs                       | 4.2.12         | Packaging tooling | BlueOak-1.0.0 [Tools/Licensing/Auditing/npm/graceful-fs/4.2.12/LICENSE.md]             |
| has-flag                          | 4.0.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/has-flag/4.0.0/license]                              |
| has-property-descriptors          | 1.0.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/has-property-descriptors/1.0.2/LICENSE]              |
| has-symbols                       | 1.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/has-symbols/1.1.0/LICENSE]                           |
| has-tostringtag                   | 1.0.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/has-tostringtag/1.0.2/LICENSE]                       |
| hasown                            | 2.0.4          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/hasown/2.0.4/LICENSE]                                |
| hosted-git-info                   | 4.1.0          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/hosted-git-info/4.1.0/LICENSE]                       |
| http-cache-semantics              | 4.3.0          | Packaging tooling | BSD-2-Clause [Tools/Licensing/Auditing/npm/http-cache-semantics/4.3.0/LICENSE]         |
| http-proxy-agent                  | 7.0.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/http-proxy-agent/7.0.2/LICENSE]                      |
| http2-wrapper                     | 1.0.3          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/http2-wrapper/1.0.3/LICENSE]                         |
| https-proxy-agent                 | 7.0.6          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/https-proxy-agent/7.0.6/LICENSE]                     |
| iconv-lite                        | 0.6.3          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/iconv-lite/0.6.3/LICENSE]                            |
| iconv-lite                        | 0.7.3          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/iconv-lite/0.7.3/LICENSE]                            |
| ieee754                           | 1.2.1          | Packaging tooling | BSD-3-Clause [Tools/Licensing/Auditing/npm/ieee754/1.2.1/LICENSE]                      |
| imurmurhash                       | 0.1.4          | Packaging tooling | MIT                                                                                    |
| inflight                          | 1.0.6          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/inflight/1.0.6/LICENSE]                              |
| inherits                          | 2.0.4          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/inherits/2.0.4/LICENSE]                              |
| ip-address                        | 10.7.8         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/ip-address/10.7.8/LICENSE]                           |
| is-fullwidth-code-point           | 3.0.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/is-fullwidth-code-point/3.0.0/license]               |
| is-interactive                    | 1.0.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/is-interactive/1.0.0/license]                        |
| is-unicode-supported              | 0.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/is-unicode-supported/0.1.0/license]                  |
| isarray                           | 1.0.0          | Packaging tooling | MIT                                                                                    |
| isbinaryfile                      | 4.0.10         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/isbinaryfile/4.0.10/LICENSE.txt]                     |
| isbinaryfile                      | 5.0.7          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/isbinaryfile/5.0.7/LICENSE.txt]                      |
| isexe                             | 2.0.0          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/isexe/2.0.0/LICENSE]                                 |
| isexe                             | 3.1.5          | Packaging tooling | BlueOak-1.0.0 [Tools/Licensing/Auditing/npm/isexe/3.1.5/LICENSE.md]                    |
| jackspeak                         | 3.4.3          | Packaging tooling | BlueOak-1.0.0 [Tools/Licensing/Auditing/npm/jackspeak/3.4.3/LICENSE.md]                |
| jake                              | 10.9.4         | Packaging tooling | Apache-2.0                                                                             |
| jiti                              | 2.7.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/jiti/2.7.0/LICENSE]                                  |
| js-yaml                           | 4.3.3          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/js-yaml/4.3.3/LICENSE]                               |
| json-buffer                       | 3.0.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/json-buffer/3.0.1/LICENSE]                           |
| json-schema-traverse              | 0.4.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/json-schema-traverse/0.4.1/LICENSE]                  |
| json-stringify-safe               | 5.0.1          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/json-stringify-safe/5.0.1/LICENSE]                   |
| json5                             | 2.2.3          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/json5/2.2.3/LICENSE.md]                              |
| jsonfile                          | 4.0.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/jsonfile/4.0.0/LICENSE]                              |
| jsonfile                          | 6.2.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/jsonfile/6.2.1/LICENSE]                              |
| keyv                              | 4.5.4          | Packaging tooling | MIT                                                                                    |
| lazy-val                          | 1.0.5          | Packaging tooling | MIT                                                                                    |
| lodash                            | 4.18.1         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/lodash/4.18.1/LICENSE]                               |
| log-symbols                       | 4.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/log-symbols/4.1.0/license]                           |
| lowercase-keys                    | 2.0.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/lowercase-keys/2.0.0/license]                        |
| lru-cache                         | 10.4.3         | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/lru-cache/10.4.3/LICENSE]                            |
| lru-cache                         | 6.0.0          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/lru-cache/6.0.0/LICENSE]                             |
| make-fetch-happen                 | 14.0.3         | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/make-fetch-happen/14.0.3/LICENSE]                    |
| matcher                           | 3.0.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/matcher/3.0.0/license]                               |
| math-intrinsics                   | 1.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/math-intrinsics/1.1.0/LICENSE]                       |
| mime                              | 2.6.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/mime/2.6.0/LICENSE]                                  |
| mime-db                           | 1.52.0         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/mime-db/1.52.0/LICENSE]                              |
| mime-types                        | 2.1.35         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/mime-types/2.1.35/LICENSE]                           |
| mimic-fn                          | 2.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/mimic-fn/2.1.0/license]                              |
| mimic-response                    | 1.0.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/mimic-response/1.0.1/license]                        |
| mimic-response                    | 3.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/mimic-response/3.1.0/license]                        |
| minimatch                         | 10.2.6         | Packaging tooling | BlueOak-1.0.0 [Tools/Licensing/Auditing/npm/minimatch/10.2.6/LICENSE.md]               |
| minimatch                         | 3.1.5          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/minimatch/3.1.5/LICENSE]                             |
| minimatch                         | 5.1.9          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/minimatch/5.1.9/LICENSE]                             |
| minimatch                         | 9.0.9          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/minimatch/9.0.9/LICENSE]                             |
| minimist                          | 1.2.8          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/minimist/1.2.8/LICENSE]                              |
| minipass                          | 3.3.6          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/minipass/3.3.6/LICENSE]                              |
| minipass                          | 7.1.3          | Packaging tooling | BlueOak-1.0.0 [Tools/Licensing/Auditing/npm/minipass/7.1.3/LICENSE.md]                 |
| minipass-collect                  | 2.0.1          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/minipass-collect/2.0.1/LICENSE]                      |
| minipass-fetch                    | 4.0.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/minipass-fetch/4.0.1/LICENSE]                        |
| minipass-flush                    | 1.0.7          | Packaging tooling | BlueOak-1.0.0 [Tools/Licensing/Auditing/npm/minipass-flush/1.0.7/LICENSE.md]           |
| minipass-pipeline                 | 1.2.4          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/minipass-pipeline/1.2.4/LICENSE]                     |
| minipass-sized                    | 1.0.3          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/minipass-sized/1.0.3/LICENSE]                        |
| minizlib                          | 3.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/minizlib/3.1.0/LICENSE]                              |
| mkdirp                            | 0.5.6          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/mkdirp/0.5.6/LICENSE]                                |
| ms                                | 2.1.3          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/ms/2.1.3/license.md]                                 |
| negotiator                        | 1.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/negotiator/1.1.0/LICENSE]                            |
| node-abi                          | 4.45.0         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/node-abi/4.45.0/LICENSE]                             |
| node-api-version                  | 0.2.1          | Packaging tooling | MIT                                                                                    |
| node-gyp                          | 11.5.0         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/node-gyp/11.5.0/LICENSE]                             |
| node-int64                        | 0.4.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/node-int64/0.4.0/LICENSE]                            |
| nopt                              | 8.1.0          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/nopt/8.1.0/LICENSE]                                  |
| normalize-url                     | 6.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/normalize-url/6.1.0/license]                         |
| object-keys                       | 1.1.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/object-keys/1.1.1/LICENSE]                           |
| once                              | 1.4.0          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/once/1.4.0/LICENSE]                                  |
| onetime                           | 5.1.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/onetime/5.1.2/license]                               |
| ora                               | 5.4.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/ora/5.4.1/license]                                   |
| p-cancelable                      | 2.1.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/p-cancelable/2.1.1/license]                          |
| p-limit                           | 3.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/p-limit/3.1.0/license]                               |
| p-map                             | 7.1.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/p-map/7.1.2/license]                                 |
| package-json-from-dist            | 1.0.1          | Packaging tooling | BlueOak-1.0.0 [Tools/Licensing/Auditing/npm/package-json-from-dist/1.0.1/LICENSE.md]   |
| path-is-absolute                  | 1.0.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/path-is-absolute/1.0.1/license]                      |
| path-key                          | 3.1.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/path-key/3.1.1/license]                              |
| path-scurry                       | 1.11.1         | Packaging tooling | BlueOak-1.0.0 [Tools/Licensing/Auditing/npm/path-scurry/1.11.1/LICENSE.md]             |
| pe-library                        | 0.4.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/pe-library/0.4.1/LICENSE]                            |
| picocolors                        | 1.1.1          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/picocolors/1.1.1/LICENSE]                            |
| picomatch                         | 4.0.7          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/picomatch/4.0.7/LICENSE]                             |
| plist                             | 3.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/plist/3.1.0/LICENSE]                                 |
| postject                          | 1.0.0-alpha.6  | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/postject/1.0.0-alpha.6/LICENSE]                      |
| proc-log                          | 5.0.0          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/proc-log/5.0.0/LICENSE]                              |
| process-nextick-args              | 2.0.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/process-nextick-args/2.0.1/license.md]               |
| progress                          | 2.0.3          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/progress/2.0.3/LICENSE]                              |
| promise-retry                     | 2.0.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/promise-retry/2.0.1/LICENSE]                         |
| proper-lockfile                   | 4.1.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/proper-lockfile/4.1.2/LICENSE]                       |
| pump                              | 3.0.4          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/pump/3.0.4/LICENSE]                                  |
| punycode                          | 2.3.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/punycode/2.3.1/LICENSE-MIT.txt]                      |
| quick-lru                         | 5.1.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/quick-lru/5.1.1/license]                             |
| read-binary-file-arch             | 1.0.6          | Packaging tooling | MIT                                                                                    |
| readable-stream                   | 2.3.8          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/readable-stream/2.3.8/LICENSE]                       |
| readable-stream                   | 3.6.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/readable-stream/3.6.2/LICENSE]                       |
| require-directory                 | 2.1.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/require-directory/2.1.1/LICENSE]                     |
| resedit                           | 1.7.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/resedit/1.7.2/LICENSE]                               |
| resolve-alpn                      | 1.2.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/resolve-alpn/1.2.1/LICENSE]                          |
| responselike                      | 2.0.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/responselike/2.0.1/LICENSE]                          |
| restore-cursor                    | 3.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/restore-cursor/3.1.0/license]                        |
| retry                             | 0.12.0         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/retry/0.12.0/License]                                |
| rimraf                            | 2.6.3          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/rimraf/2.6.3/LICENSE]                                |
| roarr                             | 2.15.4         | Packaging tooling | BSD-3-Clause [Tools/Licensing/Auditing/npm/roarr/2.15.4/LICENSE]                       |
| safe-buffer                       | 5.1.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/safe-buffer/5.1.2/LICENSE]                           |
| safe-buffer                       | 5.2.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/safe-buffer/5.2.1/LICENSE]                           |
| safer-buffer                      | 2.1.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/safer-buffer/2.1.2/LICENSE]                          |
| sanitize-filename                 | 1.6.5          | Packaging tooling | WTFPL OR ISC [Tools/Licensing/Auditing/npm/sanitize-filename/1.6.5/LICENSE.md]         |
| sax                               | 1.8.1          | Packaging tooling | BlueOak-1.0.0 [Tools/Licensing/Auditing/npm/sax/1.8.1/LICENSE.md]                      |
| semver                            | 5.7.3          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/semver/5.7.3/LICENSE]                                |
| semver                            | 6.3.2          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/semver/6.3.2/LICENSE]                                |
| semver                            | 7.7.4          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/semver/7.7.4/LICENSE]                                |
| semver-compare                    | 1.0.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/semver-compare/1.0.0/LICENSE]                        |
| serialize-error                   | 7.0.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/serialize-error/7.0.1/license]                       |
| shebang-command                   | 2.0.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/shebang-command/2.0.0/license]                       |
| shebang-regex                     | 3.0.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/shebang-regex/3.0.0/license]                         |
| signal-exit                       | 3.0.7          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/signal-exit/3.0.7/LICENSE.txt]                       |
| signal-exit                       | 4.1.0          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/signal-exit/4.1.0/LICENSE.txt]                       |
| simple-update-notifier            | 2.0.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/simple-update-notifier/2.0.0/LICENSE]                |
| smart-buffer                      | 4.2.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/smart-buffer/4.2.0/LICENSE]                          |
| socks                             | 2.8.11         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/socks/2.8.11/LICENSE]                                |
| socks-proxy-agent                 | 8.0.5          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/socks-proxy-agent/8.0.5/LICENSE]                     |
| source-map                        | 0.6.1          | Packaging tooling | BSD-3-Clause [Tools/Licensing/Auditing/npm/source-map/0.6.1/LICENSE]                   |
| source-map-support                | 0.5.21         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/source-map-support/0.5.21/LICENSE.md]                |
| sprintf-js                        | 1.1.3          | Packaging tooling | BSD-3-Clause [Tools/Licensing/Auditing/npm/sprintf-js/1.1.3/LICENSE]                   |
| ssri                              | 12.0.0         | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/ssri/12.0.0/LICENSE.md]                              |
| stat-mode                         | 1.0.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/stat-mode/1.0.0/LICENSE]                             |
| string-width                      | 4.2.3          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/string-width/4.2.3/license]                          |
| string-width                      | 5.1.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/string-width/5.1.2/license]                          |
| string-width-cjs                  | 4.2.3          | Packaging tooling | See package license                                                                    |
| string_decoder                    | 1.1.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/string_decoder/1.1.1/LICENSE]                        |
| string_decoder                    | 1.4.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/string_decoder/1.4.0/LICENSE]                        |
| strip-ansi                        | 6.0.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/strip-ansi/6.0.1/license]                            |
| strip-ansi                        | 7.2.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/strip-ansi/7.2.0/license]                            |
| strip-ansi-cjs                    | 6.0.1          | Packaging tooling | See package license                                                                    |
| sumchecker                        | 3.0.1          | Packaging tooling | Apache-2.0 [Tools/Licensing/Auditing/npm/sumchecker/3.0.1/LICENSE]                     |
| supports-color                    | 7.2.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/supports-color/7.2.0/license]                        |
| tar                               | 7.5.24         | Packaging tooling | BlueOak-1.0.0 [Tools/Licensing/Auditing/npm/tar/7.5.24/LICENSE.md]                     |
| temp                              | 0.9.4          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/temp/0.9.4/LICENSE]                                  |
| temp-file                         | 3.4.0          | Packaging tooling | MIT                                                                                    |
| tiny-async-pool                   | 1.3.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/tiny-async-pool/1.3.0/LICENSE-MIT]                   |
| tinyglobby                        | 0.2.17         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/tinyglobby/0.2.17/LICENSE]                           |
| tmp                               | 0.2.7          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/tmp/0.2.7/LICENSE]                                   |
| tmp-promise                       | 3.0.3          | Packaging tooling | MIT                                                                                    |
| truncate-utf8-bytes               | 1.0.2          | Packaging tooling | WTFPL                                                                                  |
| type-fest                         | 0.13.1         | Packaging tooling | (MIT OR CC0-1.0) [Tools/Licensing/Auditing/npm/type-fest/0.13.1/license]               |
| undici-types                      | 8.9.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/undici-types/8.9.0/LICENSE]                          |
| unique-filename                   | 4.0.0          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/unique-filename/4.0.0/LICENSE]                       |
| unique-slug                       | 5.0.0          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/unique-slug/5.0.0/LICENSE]                           |
| universalify                      | 0.1.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/universalify/0.1.2/LICENSE]                          |
| universalify                      | 2.0.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/universalify/2.0.1/LICENSE]                          |
| unzipper                          | 0.12.5         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/unzipper/0.12.5/LICENSE]                             |
| uri-js                            | 4.4.1          | Packaging tooling | BSD-2-Clause [Tools/Licensing/Auditing/npm/uri-js/4.4.1/LICENSE]                       |
| utf8-byte-length                  | 1.0.5          | Packaging tooling | (WTFPL OR MIT) [Tools/Licensing/Auditing/npm/utf8-byte-length/1.0.5/LICENSE.MIT.txt]   |
| util-deprecate                    | 1.0.2          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/util-deprecate/1.0.2/LICENSE]                        |
| wcwidth                           | 1.0.1          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/wcwidth/1.0.1/LICENSE]                               |
| which                             | 2.0.2          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/which/2.0.2/LICENSE]                                 |
| which                             | 5.0.0          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/which/5.0.0/LICENSE]                                 |
| wrap-ansi                         | 7.0.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/wrap-ansi/7.0.0/license]                             |
| wrap-ansi                         | 8.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/wrap-ansi/8.1.0/license]                             |
| wrap-ansi-cjs                     | 7.0.0          | Packaging tooling | See package license                                                                    |
| wrappy                            | 1.0.2          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/wrappy/1.0.2/LICENSE]                                |
| xmlbuilder                        | 15.1.1         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/xmlbuilder/15.1.1/LICENSE]                           |
| y18n                              | 5.0.8          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/y18n/5.0.8/LICENSE]                                  |
| yallist                           | 4.0.0          | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/yallist/4.0.0/LICENSE]                               |
| yallist                           | 5.0.0          | Packaging tooling | BlueOak-1.0.0 [Tools/Licensing/Auditing/npm/yallist/5.0.0/LICENSE.md]                  |
| yargs                             | 17.7.3         | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/yargs/17.7.3/LICENSE]                                |
| yargs-parser                      | 21.1.1         | Packaging tooling | ISC [Tools/Licensing/Auditing/npm/yargs-parser/21.1.1/LICENSE.txt]                     |
| yocto-queue                       | 0.1.0          | Packaging tooling | MIT [Tools/Licensing/Auditing/npm/yocto-queue/0.1.0/license]                           |

<!-- END GENERATED DEPENDENCY INVENTORY -->

## Included License Files

License and notice files are stored in
`4-Nine/wwwroot/licenses/` and included with packaged releases. They are also
available from Nine's **Third-Party Licenses** page without an internet
connection.

The collection includes:

- Nine's MIT License
- .NET and ASP.NET Core license and third-party notices
- SQLCipher, SQLite, and SQLitePCLRaw notices
- ElectronNET, SocketIOClient, Electron, Chromium, and generated npm packaging notices
- Bootstrap and Bootstrap Icons licenses
- QuestPDF and bundled native/component notices

Electron and Chromium root license files are included in the desktop
distribution and copied by the dependency inventory generator into
`4-Nine/wwwroot/licenses/electron/`.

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
