# Nine. - Resolved Security Advisories (2026)

**Application Version:** v1.2.2  
**Last Updated:** 2026-12-18

## Contents

- [Summary](#summary)
- [Resolved Advisory Summary](#resolved-advisory-summary)
- [GHSA-47j5-f64q-w7xc](#ghsa-47j5-f64q-w7xc)
- [GHSA-fq9x-gv3c-8fxr](#ghsa-fq9x-gv3c-8fxr)
- [GHSA-rqwp-67g9-2w53](#ghsa-rqwp-67g9-2w53)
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
| [GHSA-47j5-f64q-w7xc](#ghsa-47j5-f64q-w7xc) | ASP.NET Core Identity | Identity packages 10.0.0-10.0.15 | Identity packages 10.0.16 | v1.2.2 pre-release dependency graph | v1.2.2 | Resolved |
| [GHSA-fq9x-gv3c-8fxr](#ghsa-fq9x-gv3c-8fxr) | ASP.NET Core Identity | `Microsoft.Extensions.Identity.Core` 10.0.0-10.0.15 | `Microsoft.Extensions.Identity.Core` 10.0.16 | v1.2.2 pre-release dependency graph | v1.2.2 | Resolved |
| [GHSA-rqwp-67g9-2w53](#ghsa-rqwp-67g9-2w53) | ASP.NET Core validation | `Microsoft.Extensions.Validation` 10.0.0-10.0.15 | `Microsoft.Extensions.Validation` 10.0.16 | v1.2.2 pre-release dependency graph | v1.2.2 | Resolved |
| [GHSA-334f-vvp4-7g6p](#ghsa-334f-vvp4-7g6p) | Microsoft SignalR | `Microsoft.AspNetCore.SignalR.Common` 10.0.1 | SignalR client packages 10.0.13 | Before v1.2.2 | v1.2.2 | Resolved |
| [GHSA-2m69-gcr7-jv3q](#ghsa-2m69-gcr7-jv3q) | SQLite native library | `SQLitePCLRaw.lib.e_sqlite3` 2.1.11 | `SQLitePCLRaw.lib.e_sqlite3` 3.53.4.1-pre1 | Before v1.2.1 | v1.2.1 and later | Resolved |

## GHSA-47j5-f64q-w7xc

ASP.NET Core Identity packages 10.0.0 through 10.0.15 were affected by a
moderate-severity denial-of-service issue in passkey attestation and assertion
processing. Nine updated the ASP.NET Core Identity dependency graph to 10.0.16.

## GHSA-fq9x-gv3c-8fxr

`Microsoft.Extensions.Identity.Core` 10.0.0 through 10.0.15 was affected by a
high-severity denial-of-service issue involving costly Unicode normalization.
Nine updated the package and its transitive Identity dependencies to 10.0.16.

## GHSA-rqwp-67g9-2w53

`Microsoft.Extensions.Validation` 10.0.0 through 10.0.15 was affected by a
high-severity denial-of-service issue. Updating the Microsoft ASP.NET Core and
EF Core 10.x package graph to 10.0.16 resolves the affected transitive package.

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
