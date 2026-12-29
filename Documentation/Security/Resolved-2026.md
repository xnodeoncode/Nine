# Nine. - Resolved Security Advisories (2026)

**Application Version:** v1.3.0
**Last Updated:** 2026-12-21

## Contents

- [Summary](#summary)
- [Resolved Advisory Summary](#resolved-advisory-summary)
- [Microsoft Identity and Validation Advisories](#microsoft-identity-and-validation-advisories)
- [ElectronNET npm Advisories](#electronnet-npm-advisories)
- [GHSA-334f-vvp4-7g6p](#ghsa-334f-vvp4-7g6p)
- [GHSA-2m69-gcr7-jv3q](#ghsa-2m69-gcr7-jv3q)
- [Verification](#verification)

## Summary

This page archives dependency advisories resolved for Nine during 2026. It also
serves as the template for future annual security archives.

See the main
[Security Advisory](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Security-Advisory.md)
for current status, user actions, and private vulnerability-reporting guidance.

## Resolved Advisory Summary

| Advisory | Component | Affected dependency | Fixed dependency | Affected Nine | Fixed Nine | Status |
| --- | --- | --- | --- | --- | --- | --- |
| [GHSA-47j5-f64q-w7xc](https://github.com/advisories/GHSA-47j5-f64q-w7xc) | Microsoft Identity | Identity packages 10.0.0-10.0.15 | ASP.NET Core Identity 11.0.1 framework graph | Through v1.2.3 | v1.3.0 | Resolved |
| [GHSA-fq9x-gv3c-8fxr](https://github.com/advisories/GHSA-fq9x-gv3c-8fxr) | Microsoft Identity | `Microsoft.Extensions.Identity.Core` 10.0.0-10.0.15 | ASP.NET Core 11.0.1 framework graph | Through v1.2.3 | v1.3.0 | Resolved |
| [GHSA-rqwp-67g9-2w53](https://github.com/advisories/GHSA-rqwp-67g9-2w53) | Microsoft Validation | `Microsoft.Extensions.Validation` 10.0.0-10.0.15 | ASP.NET Core 11.0.1 framework graph | Through v1.2.3 | v1.3.0 | Resolved |
| [GHSA-5p2g-fcmc-qvqq](https://github.com/advisories/GHSA-5p2g-fcmc-qvqq) | Electron image parser | `image-size` 1.2.1 | `image-size` 2.4.0 | Through v1.2.3 | v1.3.0 | Resolved |
| [GHSA-w3rx-r6r6-pgpr](https://github.com/advisories/GHSA-w3rx-r6r6-pgpr) | Electron image parser | `image-size` 1.2.1 | `image-size` 2.4.0 | Through v1.2.3 | v1.3.0 | Resolved |
| [GHSA-rfgr-cjwv-66j6](https://github.com/advisories/GHSA-rfgr-cjwv-66j6) | Electron updater | `semver` 7.0.0-7.8.5 | `semver` 7.8.6 override | Through v1.2.3 | v1.3.0 | Resolved |
| [GHSA-334f-vvp4-7g6p](#ghsa-334f-vvp4-7g6p) | Microsoft SignalR | `Microsoft.AspNetCore.SignalR.Common` 10.0.1 | SignalR client packages 10.0.13 | Before v1.2.2 | v1.2.2 | Resolved |
| [GHSA-2m69-gcr7-jv3q](#ghsa-2m69-gcr7-jv3q) | SQLite native library | `SQLitePCLRaw.lib.e_sqlite3` 2.1.11 | `SQLitePCLRaw.lib.e_sqlite3` 3.53.4.1-pre1 | Before v1.2.1 | v1.2.1 and later | Resolved |
| [GHSA-2m69-gcr7-jv3q](#ghsa-2m69-gcr7-jv3q) | SQLite native library | `SQLitePCLRaw.lib.e_sqlite3` 2.1.11 | `Microsoft.EntityFrameworkCore.Sqlite` 11.0.1 | Before v1.2.1 | v1.3.0 and later | Resolved |

## Microsoft Identity and Validation Advisories

| Advisory | Severity | Affected dependency | Resolved dependency |
| --- | --- | --- | --- |
| [GHSA-47j5-f64q-w7xc](https://github.com/advisories/GHSA-47j5-f64q-w7xc) | Moderate | Identity packages 10.0.0-10.0.15 | ASP.NET Core Identity 11.0.1 framework graph |
| [GHSA-fq9x-gv3c-8fxr](https://github.com/advisories/GHSA-fq9x-gv3c-8fxr) | High | `Microsoft.Extensions.Identity.Core` 10.0.0-10.0.15 | ASP.NET Core 11.0.1 framework graph |
| [GHSA-rqwp-67g9-2w53](https://github.com/advisories/GHSA-rqwp-67g9-2w53) | High | `Microsoft.Extensions.Validation` 10.0.0-10.0.15 | ASP.NET Core 11.0.1 framework graph |

### Resolution

Nine v1.2.3 retained its tested Microsoft 10.0.1 dependency graph after
coordinated-package and SQLCipher compatibility testing found that the 10.0.16
upgrade could not be accepted for that patch release.

The v1.3.0 package-upgrade branch moves the Microsoft Identity, validation,
ASP.NET Core, and Entity Framework Core graph to 11.0.1. The resolved NuGet graph
reports no known vulnerable packages. Final v1.3.0 artifacts must still be
packaged and audited before release.

### User Action

Update to Nine v1.3.0. Back up the database before the upgrade
because the release includes a database schema migration.

## ElectronNET npm Advisories

| Advisory | Severity | Affected dependency | Resolved dependency |
| --- | --- | --- | --- |
| [GHSA-5p2g-fcmc-qvqq](https://github.com/advisories/GHSA-5p2g-fcmc-qvqq) | High | `image-size` 1.2.1 | `image-size` 2.4.0 |
| [GHSA-w3rx-r6r6-pgpr](https://github.com/advisories/GHSA-w3rx-r6r6-pgpr) | High | `image-size` 1.2.1 | `image-size` 2.4.0 |
| [GHSA-rfgr-cjwv-66j6](https://github.com/advisories/GHSA-rfgr-cjwv-66j6) | Moderate | `semver` 7.0.0-7.8.5 | `semver` 7.8.6 |

### Resolution

ElectronNET 0.7.0 generates its Electron host `package.json` and `main.js` from
NuGet-owned templates, so direct edits to generated output would be lost. Nine's
build now applies a narrow, deterministic compatibility step:

1. Update generated `image-size` from 1.2.1 to 2.4.0.
2. Replace the one callback-based ElectronNET splash-image lookup with the v2
   promise-based `imageSizeFromFile` API.
3. Override transitive `semver` with 7.8.6.
4. Update generated ESLint tooling to 10.17.0.
5. Re-run `npm audit` and the Electron build.

The result reports zero npm vulnerabilities. This adapter is intentionally
restricted to ElectronNET's generated package metadata and the single known API
break. Nine will not patch transitive package internals; future upstream-only
issues remain deferred to ElectronNET or the package owner.

`lodash.isequal` 4.5.0 remains present through `electron-updater` and is
deprecated, but no current advisory is attached to it. It is not replaced or
overridden in v1.3.0.

### User Action

Update to Nine v1.3.0. No additional configuration is required.

## GHSA-334f-vvp4-7g6p

| Item | Detail |
| --- | --- |
| Upstream advisory | [Microsoft.AspNetCore.SignalR.Common](https://github.com/advisories/GHSA-334f-vvp4-7g6p) |
| Affected component | `Microsoft.AspNetCore.SignalR.Common` 10.0.1 |
| Resolved components | `Microsoft.AspNetCore.SignalR.Client` and `Microsoft.AspNetCore.SignalR.Client.Core` 10.0.13 |
| Affected Nine release | Before v1.2.2 |
| Fixed Nine release | v1.2.2 |
| Status | Resolved |

### Resolution

The affected SignalR dependency path was updated to the patched 10.0.13 SignalR
client packages. The resolved application graph no longer lists
`Microsoft.AspNetCore.SignalR.Common` as a standalone package.

### User Action

Update to Nine v1.2.2 or later. No additional configuration is required.

## GHSA-2m69-gcr7-jv3q

| Item | Detail |
| --- | --- |
| Upstream advisory | [SQLitePCLRaw.lib.e_sqlite3](https://github.com/advisories/GHSA-2m69-gcr7-jv3q) |
| Affected dependency | `SQLitePCLRaw.lib.e_sqlite3` 2.1.11 |
| Fixed dependency | `SQLitePCLRaw.lib.e_sqlite3` 3.53.4.1-pre1 |
| Affected Nine release | Before v1.2.1 |
| Fixed Nine release | v1.2.1 and later |
| Status | Resolved |

### Resolution

The vulnerable native SQLite package was replaced in the resolved application
dependency graph with version 3.53.4.1-pre1.

The separate `SQLitePCLRaw.bundle_e_sqlcipher` package remains at 2.1.11. That
bundle and its SQLCipher native component are distinct from the affected
`SQLitePCLRaw.lib.e_sqlite3` package.

### User Action

Update to Nine v1.2.1 or later. No additional configuration is required.

## Verification

Before archiving an advisory:

1. Confirm the vulnerable package or version in the affected release.
2. Confirm the fixed package in the resolved dependency graph.
3. Confirm the fixed package in the packaged release artifacts.
4. Record the first fixed Nine release.
5. Link the upstream advisory or CVE.
6. Verify that the main Security Advisory summary matches this record.

---

Return to the main
[Security Advisory](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Security-Advisory.md).

**Start with Nine.** <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/house.svg" width="16" height="16" alt="">
