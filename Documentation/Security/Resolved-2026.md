# Nine. - Resolved Security Advisories (2026)

**Application Version:** v1.2.3  
**Last Updated:** 2026-12-18

## Contents

- [Summary](#summary)
- [Resolved Advisory Summary](#resolved-advisory-summary)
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
| [GHSA-334f-vvp4-7g6p](#ghsa-334f-vvp4-7g6p) | Microsoft SignalR | `Microsoft.AspNetCore.SignalR.Common` 10.0.1 | SignalR client packages 10.0.13 | Before v1.2.3 | v1.2.3 | Resolved |
| [GHSA-2m69-gcr7-jv3q](#ghsa-2m69-gcr7-jv3q) | SQLite native library | `SQLitePCLRaw.lib.e_sqlite3` 2.1.11 | `SQLitePCLRaw.lib.e_sqlite3` 3.53.4.1-pre1 | Before v1.2.1 | v1.2.1 and later | Resolved |

## GHSA-334f-vvp4-7g6p

| Item | Detail |
| --- | --- |
| Upstream advisory | [Microsoft.AspNetCore.SignalR.Common](https://github.com/advisories/GHSA-334f-vvp4-7g6p) |
| Affected component | `Microsoft.AspNetCore.SignalR.Common` 10.0.1 |
| Resolved components | `Microsoft.AspNetCore.SignalR.Client` and `Microsoft.AspNetCore.SignalR.Client.Core` 10.0.13 |
| Affected Nine release | Before v1.2.3 |
| Fixed Nine release | v1.2.3 |
| Status | Resolved |

### Resolution

The affected SignalR dependency path was updated to the patched 10.0.13 SignalR
client packages. The resolved application graph no longer lists
`Microsoft.AspNetCore.SignalR.Common` as a standalone package.

### User Action

Update to Nine v1.2.3 or later. No additional configuration is required.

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
