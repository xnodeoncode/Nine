# Nine. - Compatibility Matrix

**Application Version:** v1.3.0  
**Database Schema Version:** v1.3.0  
**Last Updated:** 2026-12-29

## Contents

- [Overview](#overview)
- [Version History](#version-history)
- [Component Details](#component-details)
- [Database Schema Versioning](#database-schema-versioning)
- [Version Compatibility](#version-compatibility)
- [Platform Support](#platform-support)
- [Database Schema Compatibility](#database-schema-compatibility)
- [Support and Resources](#support--resources)

## Overview

This matrix tracks version compatibility across Nine releases, enabling you to:

- <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/check-circle-fill.svg" width="16" height="16" alt=""> **Verify upgrade/downgrade compatibility** - Check if app versions work with your database
- <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/check-circle-fill.svg" width="16" height="16" alt=""> **Identify component versions** - Know which dependencies are installed
- <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/check-circle-fill.svg" width="16" height="16" alt=""> **Plan rollbacks safely** - Understand which versions can coexist
- <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/check-circle-fill.svg" width="16" height="16" alt=""> **Troubleshoot version mismatches** - Diagnose compatibility issues
- <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/check-circle-fill.svg" width="16" height="16" alt=""> **Track breaking changes** - See when incompatibilities were introduced

**For detailed release information**, see version-specific [Release Notes](#support--resources).

---

## Version History

| Release Date | Product | App Version | Database Schema | .NET SDK | ElectronNET | Bootstrap | QuestPDF  | Migration Required   | Breaking Changes         | Status        | Download                                                               |
| ------------ | ------- | ----------- | --------------- | -------- | ----------- | --------- | --------- | -------------------- | ------------------------ | ------------- | ---------------------------------------------------------------------- |
| Pending      | Nine    | **1.3.0**   | v1.3.0          | 11.0.1   | Core 0.7.0  | 5.3.9     | 2026.9.2  | Yes (v1.2.0→1.3.0)   | Legacy tables/fields removed | **Current** | [Release](https://github.com/xnodeoncode/Nine/releases/tag/v1.3.0)     |
| 2026-12-23   | Nine    | 1.2.3       | v1.2.0          | 10.0.1   | Core 0.4.1  | 5.3.9     | 2025.12.1 | No                   | No                       | Previous      | [Release](https://github.com/xnodeoncode/Nine/releases/tag/v1.2.3)     |
| 2026-11-26   | Nine    | 1.2.1       | v1.2.0          | 10.0.1   | Core 0.4.1  | 5.3.9     | 2025.12.1 | No                   | No                       | Previous      | [Release](https://github.com/xnodeoncode/Nine/releases/tag/v1.2.1)     |
| 2026-11-11   | Nine    | 1.2.0       | v1.2.0          | 10.0.1   | Core 0.4.1  | 5.3.3     | 2025.12.1 | Yes (v1.1.0→1.2.0)   | New tables/cols          | Previous      | [Release](https://github.com/xnodeoncode/Nine/releases/tag/v1.2.0)     |
| 2026-04-04   | Nine    | 1.1.0       | v1.1.0          | 10.0.1   | Core 0.4.1  | 5.3.3     | 2025.12.1 | Auto (EF migrations) | No                       | Previous      | [Release](https://github.com/xnodeoncode/Nine/releases/tag/v1.1.0)     |
| 2026-03-17   | Aquiis  | 1.1.3       | v1.1.0          | 10.0.1   | 23.6.2      | 5.3.3     | 2025.12.1 | No                   | No                       | Latest Aquiis | [Release](https://github.com/xnodeoncode/Aquiis/releases/tag/v1.1.3)   |
| 2026-03-11   | Nine    | 1.0.0       | v1.0.0          | 10.0.1   | Core 0.4.1  | 5.3.3     | 2025.12.1 | No                   | No                       | Superseded    | [Release](https://github.com/xnodeoncode/Nine/releases/tag/v1.0.0)     |
| 2026-03-02   | Aquiis  | 1.1.2       | v1.1.0          | 10.0.1   | 23.6.2      | 5.3.3     | 2025.12.1 | No                   | No                       | Superseded    | [Release](https://github.com/xnodeoncode/Aquiis/releases/tag/v1.1.2)   |
| 2026-03-01   | Aquiis  | 1.1.1       | v1.1.0          | 10.0.1   | 23.6.2      | 5.3.3     | 2025.12.1 | No                   | No                       | Superseded    | [Release](https://github.com/xnodeoncode/Aquiis/releases/tag/v1.1.1.0) |
| 2026-02-19   | Aquiis  | 1.1.0       | v1.1.0          | 10.0.1   | 23.6.2      | 5.3.3     | 2025.12.1 | Yes (v1.0.0→1.1.0)   | New tables/cols          | Superseded    | [Release](https://github.com/xnodeoncode/Aquiis/releases/tag/v1.1.0)   |
| 2026-01-29   | Aquiis  | 1.0.1       | v1.0.0          | 10.0.1   | 23.6.2      | 5.3.3     | 2025.12.1 | No                   | No                       | Superseded    | [Release](https://github.com/xnodeoncode/Aquiis/releases/tag/v1.0.1)   |
| 2026-01-28   | Aquiis  | 1.0.0       | v1.0.0          | 10.0.1   | 23.6.2      | 5.3.3     | 2025.12.1 | No                   | No                       | Superseded    | [Release](https://github.com/xnodeoncode/Aquiis/releases/tag/v1.0.0)   |

> **Note:** Nine began as a fork of Aquiis at v1.0.0. Releases listed under the **Product** column as Aquiis were published in the
> [Aquiis repository](https://github.com/xnodeoncode/Aquiis). Check the
> **Database Schema** column when importing data from an Aquiis version into Nine, because the schemas differ between versions.
> Schema versions follow the application's MAJOR.MINOR version (`MAJOR.MINOR.0`), and patch releases never change the schema,
> so app v1.1.x always uses schema v1.1.0.

---

## Component Details

### Core Framework

| Component         | Current Version | Purpose          | Upgrade Notes                     |
| ----------------- | --------------- | ---------------- | --------------------------------- |
| **.NET runtime**  | 11.0.1          | Runtime platform | Self-contained in packaged builds |
| **ASP.NET Core**  | 11.0.1          | Web framework    | Included in the application       |
| **Blazor Server** | 11.0.1          | UI framework     | Included with ASP.NET Core        |

### Desktop Integration

| Component               | Current Version | Purpose           | Upgrade Notes                                                      |
| ----------------------- | --------------- | ----------------- | ------------------------------------------------------------------ |
| **ElectronNET Core**    | 0.7.0           | Desktop framework | Uses ElectronNET Core MSBuild generation and compatibility targets |
| ~~**ElectronNET.API**~~ | 23.6.2          | Desktop framework | Deprecated - used in earlier releases                              |
| **Electron**            | 45.5.0          | Desktop runtime   | Generated by ElectronNET Core                                      |
| **electron-builder**    | 26.11.x         | Build/packaging   | Controls AppImage/exe generation                                   |

### Database & Storage

| Component           | Current Version       | Purpose             | Upgrade Notes                                  |
| ------------------- | --------------------- | ------------------- | ---------------------------------------------- |
| **SQLite**          | 3.53.4                | Database engine     | Supplied by the EF Core 11 bundle              |
| **SQLCipher**       | 4.5.2 / bundle 2.1.11 | Database encryption | Explicitly selected before EF initialization   |
| **EF Core**         | 11.0.1                | ORM                 | Compiled model regenerated for EF 11           |
| **Database Schema** | v1.3.0 (Nine)         | Data structure      | Tracks with app version MAJOR.MINOR milestones |

### UI & Front-end

| Component           | Current Version | Purpose       | Upgrade Notes                 |
| ------------------- | --------------- | ------------- | ----------------------------- |
| **Bootstrap**       | 5.3.9           | CSS framework | Generally backward compatible |
| **Bootstrap Icons** | 1.13.2          | Icon font     | Additive changes only         |

### Document Generation

| Component    | Current Version | Purpose        | Upgrade Notes                                       |
| ------------ | --------------- | -------------- | --------------------------------------------------- |
| **QuestPDF** | 2026.9.2        | PDF generation | Font registration APIs updated separately as needed |

---

## Database Schema Versioning

### Schema Version Strategy

- **v1.3.0** (Nine)
  - Upgraded .NET, ASP.NET Core, and EF Core from 10.x to 11.0.1
  - Upgraded ElectronNET Core from 0.4.1 to 0.7.0, Electron from 30.4.0 to 45.5.0, and electron-builder to 26.11
  - Upgraded QuestPDF from 2025.12.1 to 2026.9.2
  - Removed obsolete email/SMS fields from `Notifications` and `NotificationPreferences`
  - Removed `IsDeleted`; archive metadata is now the only recoverable removal state
  - Removed the legacy prospect/application, checklist, lease-offer, investment-pool, and maintenance-request models
  - Replaced maintenance requests with direct repairs; existing repairs receive linked calendar events
  - Removed unused SendGrid/Twilio settings entities and provider interfaces
  - Added schema-aware database preview/import behavior and sample-data filtering
  - Regenerated the EF Core compiled model with EF 11 product-version metadata
  - Database filename: `app_v1.3.0.db`

- **v1.2.0** (Nine)
  - Added tables for tracking property expenses
  - Added columns to support data archiving
  - Modified/removed columns to support updates to lease management
  - Database filename: `app_v1.2.0.db`

- **v1.1.0** (Nine): Database encryption and sample data features
  - Added DatabaseSettings table for encryption state tracking
  - Added IsSampleData column to all entities (30+ tables)
  - Fixed multi-tenant invoice/payment indexes
  - Database filename: `app_v1.1.0.db`

- **v1.0.0** (Nine): Initial production schema
  - Entity models stabilized for production
  - Schema managed via EF Core Migrations
  - Database filename: `app_v1.0.0.db`

- **v0.0.0** (Professional): Pre-v1.0.0 rapid iteration
  - Schema changes without version increments
  - Allows fast development iterations
  - Database filename: `app_v0.0.0.db`

- **Future versions**:
  - **PATCH** (v1.0.X): No schema changes — same DB file
  - **MINOR** (v1.X.0): Any schema change completed safely and automatically by EF Core or reviewed migration SQL — new DB file
  - **MAJOR** (vX.0.0): Breaking schema/data conversion requiring manual intervention or an irreversible semantic change — new DB file + backup enforced

#### Schema Change Classification

| Change Type                                          | Version       | DB File Changes | EF Compatible                                                                                                                                                      | Notes                                                                                                     |
| ---------------------------------------------------- | ------------- | --------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------- |
| Add nullable column                                  | MINOR         | Yes             | <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/check-circle-fill.svg" width="16" height="16" alt=""> Yes             | Existing rows get NULL automatically; advance the schema version                                          |
| Add new table                                        | MINOR         | Yes             | <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/check-circle-fill.svg" width="16" height="16" alt=""> Yes             | Advance the schema version even when existing data is unaffected                                          |
| Add new index                                        | MINOR         | Yes             | <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/check-circle-fill.svg" width="16" height="16" alt=""> Yes             | Advance the schema version                                                                                |
| Remove column (unused/obsolete)                      | MINOR         | Yes             | <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/check-circle-fill.svg" width="16" height="16" alt=""> Yes             | EF generates `DropColumn`; data lost                                                                      |
| Remove table                                         | MINOR         | Yes             | <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/check-circle-fill.svg" width="16" height="16" alt=""> Yes             | EF generates `DropTable`; data lost                                                                       |
| Add non-nullable column with default/backfill        | MINOR         | Yes             | <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/check-circle-fill.svg" width="16" height="16" alt=""> Yes             | EF adds column + default; migration review required                                                       |
| Rename column or table                               | MINOR / MAJOR | Yes             | <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/exclamation-triangle-fill.svg" width="16" height="16" alt=""> Partial | MINOR when a reviewed rename preserves all data; MAJOR when conversion or manual intervention is required |
| Change column type (compatible, e.g. int → bigint)   | MINOR         | Yes             | <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/check-circle-fill.svg" width="16" height="16" alt=""> Yes             | Verify generated migration and data integrity                                                             |
| Change column type (incompatible, e.g. string → int) | MAJOR         | Yes             | <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/x-circle-fill.svg" width="16" height="16" alt=""> No                  | EF cannot convert data; manual migration script needed                                                    |
| Restructure relationship or foreign key              | MINOR / MAJOR | Yes             | <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/exclamation-triangle-fill.svg" width="16" height="16" alt=""> Partial | MINOR when automatic; MAJOR if data semantics or cardinality require manual conversion                    |

> **SQLite note:** SQLite does not implement every `ALTER TABLE` form used by
> other database engines. EF Core's SQLite provider may rebuild a table to apply
> column, constraint, type, or foreign-key changes. Some operations require
> reviewed raw SQL or a custom migration because the EF abstraction is not
> supported by the provider. A rebuild or custom migration does not by itself make
> the release MAJOR; it is MAJOR only when the operation is breaking, cannot be
> completed safely and automatically, or requires user intervention.

> **Rollback note:** PATCH releases share the same DB file and do not change the
> schema. Rollback across MINOR or MAJOR schema versions requires a compatible
> migration path and a verified backup.

---

## Version Compatibility

### Rollback Safety

| From Version | To Version | Database Compatible                                                                                                                                              | Safe Rollback                                                                                                                                          | Notes                                 |
| ------------ | ---------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------- |
| v1.1.0       | v1.0.1     | <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/x-circle-fill.svg" width="16" height="16" alt=""> No (v1.1.0→1.0.0) | <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/x-circle-fill.svg" width="16" height="16" alt=""> No      | v1.0.1 missing DatabaseSettings table |
| v1.0.1       | v1.0.0     | <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/check-circle-fill.svg" width="16" height="16" alt=""> Yes (v1.0.0)  | <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/check-circle-fill.svg" width="16" height="16" alt=""> Yes | Drop-in replacement                   |
| v1.1.0       | v1.0.0     | <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/x-circle-fill.svg" width="16" height="16" alt=""> No (v1.1.0→1.0.0) | <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/x-circle-fill.svg" width="16" height="16" alt=""> No      | v1.0.0 missing DatabaseSettings table |

### Upgrade Compatibility

| From Application Version | To Application Version | Migration Type | Breaking Changes | Database Schema | Notes                                                              |
| ------------------------ | ---------------------- | -------------- | ---------------- | --------------- | ------------------------------------------------------------------ |
| v1.2.3                   | v1.3.0                 | Automatic      | No manual steps | v1.3.0          | Framework upgrades; archive/delete cleanup; legacy model removal; repair/calendar migration |
| v1.2.1                   | v1.2.3                 | None           | No               | v1.2.0          | No schema changes                                                  |
| v1.2.0                   | v1.2.1                 | None           | No               | v1.2.0          | No schema changes                                                  |
| v1.1.0                   | v1.2.0                 | Automatic      | No               | v1.2.0          | New tables, new columns, dropped columns and indexes               |
| v1.0.1                   | v1.1.0                 | Automatic      | No               | v1.1.0          | New DatabaseSettings table, IsSampleData columns                   |
| v1.0.0                   | v1.0.1                 | None           | Yes              | v1.0.0          | Drop-in replacement                                                |
| v0.3.0                   | v0.3.1                 | Automatic      | No               | v0.3.0          | New database path                                                  |

**For detailed migration procedures**, see version-specific Release Notes.

---

## Platform Support

| Platform                | v1.0.0 | v1.0.1 | v1.1.0 | v1.2.0 | v1.2.1 | v1.2.3 | v1.3.0 | Notes                                                                                             |
| ----------------------- | ------ | ------ | ------ | ------ | ------ | ------ | ------ | ------------------------------------------------------------------------------------------------- |
| **Linux (AppImage)**    | Yes    | Yes    | Yes    | Yes    | Yes    | Yes    | Yes    | Tested on RHEL, Ubuntu, Arch Linux, and EndeavourOS; see the Installation Guide for prerequisites |
| **Windows 10/11 (x64)** | Yes    | Yes    | Yes    | Yes    | Yes    | Yes    | Yes    | Windows installer and portable executable; Windows 11 Pro tested                                  |
| **macOS**               | No     | No     | No     | No     | No     | No     | No     | Currently not distributed                                                                         |

For current hardware, operating-system, `fusermount3`, AppImage runtime, AppArmor, and storage
prerequisites, see the
[Installation Guide](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Installation-Guide.md).

---

## Database Schema Compatibility

| Application Version | Database Schema Version | Database Filename | Forward Compatible  | Backward Compatible | Notes                                                             |
| ------------------- | ----------------------- | ----------------- | ------------------- | ------------------- | ----------------------------------------------------------------- |
| v1.3.0              | v1.3.0                  | app_v1.3.0.db     | Yes (auto-migrated) | No                  | Removes obsolete legacy tables/columns; direct Repair model        |
| v1.2.3              | v1.2.0                  | app_v1.2.0.db     | Yes (auto-migrated) | Yes                 | Path: Linux - ~/.config/Nine/, Windows - ~\APPDATA\Roaming\Nine\  |
| v1.2.1              | v1.2.0                  | app_v1.2.0.db     | Yes (auto-migrated) | Yes                 | Path: Linux - ~/.config/Nine/, Windows - ~\APPDATA\Roaming\Nine\  |
| v1.2.0              | v1.2.0                  | app_v1.2.0.db     | Yes (auto-migrated) | No                  | Path: Linux - ~/.config/Nine/, Windows - ~\APPDATA\Roaming\Nine\  |
| v1.1.0              | v1.1.0                  | app_v1.1.0.db     | Yes (auto-migrated) | No                  | Path: Linux - ~/.config/Nine/, Windows - ~\APPDATA\Roaming\Nine\  |
| v1.0.0              | v1.0.0                  | app_v1.0.0.db     | Yes (auto-migrated) | NO                  | Path: Linux - ~/.config/Nine/, Windows - ~\APPDATA\Roaming\Nine\  |

**Key:**

- **Forward Compatible**: Newer app can open older database
- **Backward Compatible**: Older app can open newer database. However, an earlier version of the application may not display all data elements.

## Support & Resources

### Release Notes

Go to the [Releases](https://github.com/xnodeoncode/Nine/releases/) page and click on a specific release to see the notes.

### Getting Help

- <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/envelope.svg" width="16" height="16" alt=""> **Email:** [cisguru@outlook.com](mailto:cisguru@outlook.com?subject=Nine%20Support%20-%20Compatibility%20Matrix)
- <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/bug.svg" width="16" height="16" alt=""> **Bug Reports:** [GitHub Issues](https://github.com/xnodeoncode/Nine/issues)
- <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/book.svg" width="16" height="16" alt=""> **Documentation:** [/Documentation/](https://github.com/xnodeoncode/Nine/tree/main/Documentation)

---

**Start with Nine.** <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/house.svg" width="16" height="16" alt="">
