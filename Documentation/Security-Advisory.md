# Nine. - Security Advisory

**Application Version:** v1.3.0  
**Database Schema Version:** v1.3.0  
**Last Updated:** 2026-12-29

## Contents

- [Current Status](#current-status)
- [Resolved Advisories](#resolved-advisories)
- [User Actions](#user-actions)
- [Reporting a Vulnerability](#reporting-a-vulnerability)
- [Verification Process](#verification-process)
- [Additional Resources](#additional-resources)

## Current Status

Nine v1.3.0 upgrades the Microsoft package graph from 10.x to 11.0.1, resolving
the three Microsoft Identity and validation advisories present through v1.2.3. The
resolved dependency graph reports no known NuGet vulnerabilities at this time.
The generated ElectronNET npm graph is also audited. Fixed `image-size` and
`semver` versions are applied through a narrowly scoped build-time compatibility
step.

When a dependency advisory affects Nine, the project:

1. Assesses whether the affected dependency is present in the resolved application
   graph.
2. Determines whether Nine's use of the component exposes the reported behavior.
3. Applies and verifies an available fixed or mitigated dependency version.
4. Confirms the resolved dependency in packaged release artifacts.
5. Publishes the affected and fixed Nine versions here.

## Resolved Advisories

| Advisory                                                                 | Component             | Affected dependency                                 | Fixed dependency                              | Affected Nine  | Fixed Nine       | Status   |
| ------------------------------------------------------------------------ | --------------------- | --------------------------------------------------- | --------------------------------------------- | -------------- | ---------------- | -------- |
| [GHSA-47j5-f64q-w7xc](https://github.com/advisories/GHSA-47j5-f64q-w7xc) | Microsoft Identity    | Identity packages 10.0.0-10.0.15                    | ASP.NET Core Identity 11.0.1 framework graph  | Through v1.2.3 | v1.3.0           | Resolved |
| [GHSA-fq9x-gv3c-8fxr](https://github.com/advisories/GHSA-fq9x-gv3c-8fxr) | Microsoft Identity    | `Microsoft.Extensions.Identity.Core` 10.0.0-10.0.15 | ASP.NET Core 11.0.1 framework graph           | Through v1.2.3 | v1.3.0           | Resolved |
| [GHSA-rqwp-67g9-2w53](https://github.com/advisories/GHSA-rqwp-67g9-2w53) | Microsoft Validation  | `Microsoft.Extensions.Validation` 10.0.0-10.0.15    | ASP.NET Core 11.0.1 framework graph           | Through v1.2.3 | v1.3.0           | Resolved |
| [GHSA-5p2g-fcmc-qvqq](https://github.com/advisories/GHSA-5p2g-fcmc-qvqq) | Electron image parser | `image-size` 1.2.1                                  | `image-size` 2.4.0                            | Through v1.2.3 | v1.3.0           | Resolved |
| [GHSA-w3rx-r6r6-pgpr](https://github.com/advisories/GHSA-w3rx-r6r6-pgpr) | Electron image parser | `image-size` 1.2.1                                  | `image-size` 2.4.0                            | Through v1.2.3 | v1.3.0           | Resolved |
| [GHSA-rfgr-cjwv-66j6](https://github.com/advisories/GHSA-rfgr-cjwv-66j6) | Electron updater      | `semver` 7.0.0-7.8.5                                | `semver` 7.8.6 override                       | Through v1.2.3 | v1.3.0           | Resolved |
| [GHSA-334f-vvp4-7g6p](https://github.com/advisories/GHSA-334f-vvp4-7g6p) | Microsoft SignalR     | `Microsoft.AspNetCore.SignalR.Common` 10.0.1        | SignalR client packages 10.0.13               | Before v1.2.2  | v1.2.2           | Resolved |
| [GHSA-2m69-gcr7-jv3q](https://github.com/advisories/GHSA-2m69-gcr7-jv3q) | SQLite native library | `SQLitePCLRaw.lib.e_sqlite3` 2.1.11                 | `SQLitePCLRaw.lib.e_sqlite3` 3.53.4.1-pre1    | Before v1.2.1  | v1.2.1 and later | Resolved |
| [GHSA-2m69-gcr7-jv3q](https://github.com/advisories/GHSA-2m69-gcr7-jv3q) | SQLite native library | `SQLitePCLRaw.lib.e_sqlite3` 2.1.11                 | `Microsoft.EntityFrameworkCore.Sqlite` 11.0.1 | Before v1.2.1  | v1.3.0 and later | Resolved |

ElectronNET 0.7.0 regenerates its `package.json` from NuGet-owned templates.
Nine therefore applies the npm fixes reproducibly during build rather than
editing generated files. The compatibility step:

- pins `image-size` 2.4.0 and migrates the one ElectronNET splash-screen call
  from its removed callback API to `imageSizeFromFile`;
- overrides transitive `semver` to 7.8.6;
- upgrades the generated ESLint development dependency to 10.17.0;
- preserves the narrowly scoped npm script approvals required to install
  Electron and electron-winstaller.

This is intentionally limited to generated ElectronNET dependencies and the
single affected API call. Patches to transitive package internals remain
out of scope; those will be deferred to ElectronNET or the owning upstream
package. `lodash.isequal` is still reported as deprecated by
`electron-updater`, but is not a vulnerability and remains upstream-owned.

### Archive

Security advisory details are retained in annual archive pages:

- [Resolved Advisories — 2026](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Security/Resolved-2026.md)

## User Actions

- Install the latest supported Nine release.
- Keep normal database backups before upgrading.
- Do not share database files, encryption passwords, tenant information, or logs
  when reporting a security issue.
- If you cannot update, contact the maintainer for release-specific guidance.

No additional configuration is required for the resolved advisories listed here.

## Reporting a Vulnerability

Do not report an exploitable vulnerability in a public GitHub issue, discussion,
pull request, or review.

Report it privately to:

- [cisguru@outlook.com](mailto:cisguru@outlook.com?subject=Nine%20Security%20Report)

Include, when available:

- The affected Nine version
- Operating system and distribution
- Installation format
- A minimal reproduction
- Expected and actual behavior
- The potential impact
- The relevant advisory or CVE identifier

Do not include passwords, database files, encryption keys, personal information,
tenant information, payment details, or production backups.

## Verification Process

For each release, maintainers verify:

1. The NuGet vulnerability report is reviewed, and any open advisories are
   documented as planned, accepted risk, or resolved.
2. Packaged Windows and Linux artifacts contain the intended native components.
3. Fixed dependency versions remain present after packaging.
4. Application and release checksums match the files published for the release.
5. This advisory and the release verification document identify the same affected
   and fixed versions.

Detailed dependency-resolution notes and package commands belong in release build
and verification records rather than in the public impact summary.

## Additional Resources

- [Third-Party Licensing Notices](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Third-Party-Licensing-Notices.md)
- [Nine Releases](https://github.com/xnodeoncode/Nine/releases)
- [Database Management Guide](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Database-Management-Guide.md)

---

**Start with Nine.** <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/house.svg" width="16" height="16" alt="">
