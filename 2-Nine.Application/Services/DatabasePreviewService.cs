using Nine.Application.Models.DTOs;
using Nine.Core.Constants;
using Nine.Core.Interfaces;
using Nine.Core.Interfaces.Services;
using Nine.Infrastructure.Data;
using Nine.Infrastructure.Interfaces;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace Nine.Application.Services;

/// <summary>
/// Service for previewing backup databases in read-only mode and importing data from them.
/// Allows viewing database contents without overwriting the active database.
/// </summary>
public class DatabasePreviewService
{
    private readonly IPathService _pathService;
    private readonly IKeychainService _keychain;
    private readonly ApplicationDbContext _activeContext;
    private readonly IUserContextService _userContext;
    private readonly ILogger<DatabasePreviewService> _logger;

    public DatabasePreviewService(
        IPathService pathService,
        IKeychainService keychain,
        ApplicationDbContext activeContext,
        IUserContextService userContext,
        ILogger<DatabasePreviewService> logger)
    {
        _pathService = pathService;
        _keychain = keychain;
        _activeContext = activeContext;
        _userContext = userContext;
        _logger = logger;
    }

    // -------------------------------------------------------------------------
    // Path helpers
    // -------------------------------------------------------------------------

    private async Task<string> GetBackupDirectoryAsync()
    {
        var dbPath = await _pathService.GetDatabasePathAsync();
        return Path.Combine(Path.GetDirectoryName(dbPath)!, "Backups");
    }

    private async Task<string> GetDataDirectoryAsync()
    {
        var dbPath = await _pathService.GetDatabasePathAsync();
        return Path.GetDirectoryName(dbPath)!;
    }

    private async Task<string> GetBackupFilePathAsync(string backupFileName)
    {
        // Security: prevent path traversal
        var safeFileName = Path.GetFileName(backupFileName);
        var backupPath = Path.Combine(await GetBackupDirectoryAsync(), safeFileName);
        if (File.Exists(backupPath))
            return backupPath;

        // Fall back to data directory (e.g. app_v1.0.0.db living alongside the active DB)
        var dataPath = Path.Combine(await GetDataDirectoryAsync(), safeFileName);
        return dataPath;
    }

    // -------------------------------------------------------------------------
    // Encryption helpers
    // -------------------------------------------------------------------------

    /// <summary>
    /// Check if a backup database file is encrypted
    /// </summary>
    public async Task<bool> IsDatabaseEncryptedAsync(string backupFileName)
    {
        var backupPath = await GetBackupFilePathAsync(backupFileName);

        if (!File.Exists(backupPath))
        {
            _logger.LogWarning("Backup file not found: {Path}", backupPath);
            return false;
        }

        try
        {
            using var conn = new SqliteConnection(CreateBackupConnectionString(backupPath));
            await conn.OpenAsync();
            using var cmd = conn.CreateCommand();
            cmd.CommandText = "SELECT count(*) FROM sqlite_master;";
            await cmd.ExecuteScalarAsync();
            return false;
        }
        catch (SqliteException ex) when (
            ex.Message.Contains("file is not a database") ||
            ex.Message.Contains("file is encrypted") ||
            ex.SqliteErrorCode == 26)
        {
            _logger.LogInformation("Backup database {FileName} is encrypted", backupFileName);
            return true;
        }
    }

    /// <summary>
    /// Try to get the database password from the keychain
    /// </summary>
    public async Task<string?> TryGetKeychainPasswordAsync()
    {
        await Task.CompletedTask;
        return _keychain.RetrieveKey();
    }

    /// <summary>
    /// Verify that a password can decrypt the backup database
    /// </summary>
    public async Task<DatabaseOperationResult> VerifyPasswordAsync(string backupFileName, string password)
    {
        var backupPath = await GetBackupFilePathAsync(backupFileName);

        try
        {
            using var conn = new SqliteConnection(CreateBackupConnectionString(backupPath));
            await conn.OpenAsync();
            using (var cmd = conn.CreateCommand())
            {
                cmd.CommandText = $"PRAGMA key = '{password}';";
                await cmd.ExecuteNonQueryAsync();
            }
            using (var cmd = conn.CreateCommand())
            {
                cmd.CommandText = "SELECT count(*) FROM sqlite_master;";
                await cmd.ExecuteScalarAsync();
            }
            return DatabaseOperationResult.SuccessResult("Password verified successfully");
        }
        catch (SqliteException)
        {
            return DatabaseOperationResult.FailureResult("Incorrect password");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error verifying password for {FileName}", backupFileName);
            return DatabaseOperationResult.FailureResult($"Error: {ex.Message}");
        }
    }

    /// <summary>
    /// Save database password to the OS keychain
    /// </summary>
    public async Task SavePasswordToKeychainAsync(string password)
    {
        await Task.CompletedTask;
        _keychain.StoreKey(password, "Nine Database Password");
        _logger.LogInformation("Password saved to keychain");
    }

    // -------------------------------------------------------------------------
    // Other DB file discovery
    // -------------------------------------------------------------------------

    /// <summary>
    /// Returns database files found in the data directory that are NOT backups and NOT the active DB.
    /// These are typically versioned databases from previous app versions (e.g. app_v1.0.0.db).
    /// </summary>
    public async Task<List<OtherDatabaseFile>> GetOtherDatabaseFilesAsync()
    {
        var results = new List<OtherDatabaseFile>();
        var dataDir = await GetDataDirectoryAsync();
        var activeDbPath = await _pathService.GetDatabasePathAsync();

        if (!Directory.Exists(dataDir))
            return results;

        foreach (var filePath in Directory.GetFiles(dataDir, "*.db"))
        {
            // Skip the active database
            if (string.Equals(filePath, activeDbPath, StringComparison.OrdinalIgnoreCase))
                continue;

            var info = new FileInfo(filePath);
            results.Add(new OtherDatabaseFile
            {
                FileName = info.Name,
                FilePath = filePath,
                FileSizeBytes = info.Length,
                LastModified = info.LastWriteTime
            });
        }

        return results.OrderByDescending(f => f.LastModified).ToList();
    }

    /// <summary>
    /// Copies a database file from the data directory into the Backups folder so it can be
    /// previewed and imported via the standard backup workflow.
    /// </summary>
    public async Task<DatabaseOperationResult> AddToBackupsAsync(string sourceFilePath)
    {
        try
        {
            var safeFileName = Path.GetFileName(sourceFilePath);
            if (!File.Exists(sourceFilePath))
                return DatabaseOperationResult.FailureResult($"File not found: {safeFileName}");

            var backupDir = await GetBackupDirectoryAsync();
            Directory.CreateDirectory(backupDir);

            var destPath = Path.Combine(backupDir, safeFileName);
            if (File.Exists(destPath))
                return DatabaseOperationResult.SuccessResult($"{safeFileName} is already in backups.");

            File.Copy(sourceFilePath, destPath);
            _logger.LogInformation("Added {FileName} to backups", safeFileName);
            return DatabaseOperationResult.SuccessResult($"{safeFileName} added to backups.");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error adding file to backups");
            return DatabaseOperationResult.FailureResult($"Error: {ex.Message}");
        }
    }

    /// <summary>
    /// Deletes a database file from disk. Works for both backup files and other database files.
    /// Refuses to delete the currently active database.
    /// </summary>
    public async Task<DatabaseOperationResult> DeleteDatabaseFileAsync(string filePath)
    {
        try
        {
            var safeFileName = Path.GetFileName(filePath);
            if (!File.Exists(filePath))
                return DatabaseOperationResult.FailureResult($"File not found: {safeFileName}");

            // Safety: never delete the active database
            var activeConnString = _activeContext.Database.GetConnectionString() ?? "";
            var activeDbPathRaw = activeConnString
                .Replace("DataSource=", "", StringComparison.OrdinalIgnoreCase)
                .Replace("Data Source=", "", StringComparison.OrdinalIgnoreCase)
                .Split(';')[0]
                .Trim();
            var activeDbPath = Path.GetFullPath(activeDbPathRaw);

            if (string.Equals(Path.GetFullPath(filePath), activeDbPath, StringComparison.OrdinalIgnoreCase))
                return DatabaseOperationResult.FailureResult("Cannot delete the active database.");

            File.Delete(filePath);
            _logger.LogInformation("Deleted database file {FileName}", safeFileName);
            return DatabaseOperationResult.SuccessResult($"{safeFileName} deleted.");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error deleting database file");
            return DatabaseOperationResult.FailureResult($"Error: {ex.Message}");
        }
    }

    // -------------------------------------------------------------------------
    // Schema compatibility - required columns per entity
    // -------------------------------------------------------------------------
    // Required: if ANY of these is absent from the backup table, that entity is
    //           skipped entirely (counts as 0 imported, notes the gap).
    // Tracking: CreatedOn/CreatedBy/LastModifiedOn/LastModifiedBy are preserved
    //           when present — so import history is maintained.
    // Additive: columns added in newer schema versions (e.g. IsSampleData) are
    //           not in the intersection so they receive the active DB default.
    // -------------------------------------------------------------------------

    private static readonly HashSet<string> PropertyRequiredCols    = new(StringComparer.OrdinalIgnoreCase)
        { "Id", "OrganizationId", "Address", "City", "State", "ZipCode", "PropertyType", "Status" };

    private static readonly HashSet<string> TenantRequiredCols      = new(StringComparer.OrdinalIgnoreCase)
        { "Id", "OrganizationId", "FirstName", "LastName", "Email" };

    private static readonly HashSet<string> LeaseRequiredCols       = new(StringComparer.OrdinalIgnoreCase)
        { "Id", "OrganizationId", "PropertyId", "TenantId", "StartDate", "EndDate", "MonthlyRent", "Status" };

    private static readonly HashSet<string> InvoiceRequiredCols     = new(StringComparer.OrdinalIgnoreCase)
        { "Id", "OrganizationId", "LeaseId", "InvoiceNumber", "DueOn", "Amount", "Status" };

    private static readonly HashSet<string> PaymentRequiredCols     = new(StringComparer.OrdinalIgnoreCase)
        { "Id", "OrganizationId", "InvoiceId", "PaymentNumber", "PaidOn", "Amount", "PaymentMethod" };

    private static readonly HashSet<string> RepairRequiredCols      = new(StringComparer.OrdinalIgnoreCase)
        { "Id", "OrganizationId", "PropertyId", "Description" };

    private static readonly HashSet<string> DocumentRequiredCols    = new(StringComparer.OrdinalIgnoreCase)
        { "Id", "OrganizationId", "FileName", "FileData" };

    private static readonly HashSet<string> CalendarEventRequiredCols = new(StringComparer.OrdinalIgnoreCase)
        { "Id", "OrganizationId", "Title", "StartOn", "EventType", "Status" };

    private static readonly HashSet<string> InspectionRequiredCols  = new(StringComparer.OrdinalIgnoreCase)
        { "Id", "OrganizationId", "PropertyId", "CompletedOn", "InspectionType" };

    private static readonly HashSet<string> SecurityDepositRequiredCols = new(StringComparer.OrdinalIgnoreCase)
        { "Id", "OrganizationId", "LeaseId", "TenantId", "Amount", "DateReceived", "PaymentMethod", "Status" };

    private static readonly HashSet<string> NoteRequiredCols        = new(StringComparer.OrdinalIgnoreCase)
        { "Id", "OrganizationId", "Content", "EntityType", "EntityId" };

    private static readonly HashSet<string> NotificationRequiredCols = new(StringComparer.OrdinalIgnoreCase)
        { "Id", "OrganizationId", "Title", "Message", "Type", "Category", "RecipientUserId", "SentOn" };

    private static readonly ImportTableSpec[] AdditionalImportSpecs =
    {
        new("PropertyExpenses", new(StringComparer.OrdinalIgnoreCase)
            { "Id", "OrganizationId", "PropertyId", "ExpenseType", "Amount", "EffectiveDate" }),
        new("ExpenseDues", new(StringComparer.OrdinalIgnoreCase)
            { "Id", "OrganizationId", "PropertyExpenseId", "PropertyId", "DueDate", "AmountDue" }),
        new("ExpensePayments", new(StringComparer.OrdinalIgnoreCase)
            { "Id", "OrganizationId", "ExpenseDueId", "AmountPaid", "PaidOn" }),
        new("CalendarSettings", new(StringComparer.OrdinalIgnoreCase)
            { "Id", "OrganizationId", "EntityType", "ShowOnCalendar", "AutoCreateEvents" }),
        new("WorkflowAuditLogs", new(StringComparer.OrdinalIgnoreCase)
            { "Id", "OrganizationId", "EntityType", "EntityId", "Action", "ToStatus", "PerformedBy", "PerformedOn" })
    };

    private sealed record ImportTableSpec(string TableName, HashSet<string> RequiredColumns);

    /// <summary>
    /// Maps backup column names to their renamed equivalents in the current active schema.
    /// Add an entry here whenever a column is renamed between eras.
    /// Key = backup (old) name, Value = active (new) name.
    /// </summary>
    private static readonly Dictionary<string, string> ColumnAliases = new(StringComparer.OrdinalIgnoreCase)
    {
        { "IsAvailable", "IsActive" }  // Properties.IsAvailable renamed to IsActive in RenameIsAvailableToIsActive
    };

    // -------------------------------------------------------------------------
    // Schema helpers
    // -------------------------------------------------------------------------

    /// <summary>
    /// Returns the set of column names for a table in the given connection.
    /// </summary>
    private static async Task<HashSet<string>> GetTableColumnsAsync(
        SqliteConnection conn, string tableName, string schema = "main")
    {
        var cols = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        try
        {
            using var cmd = conn.CreateCommand();
            cmd.CommandText = $"PRAGMA {schema}.table_info([{tableName}])";
            using var r = await cmd.ExecuteReaderAsync();
            while (await r.ReadAsync())
                cols.Add(r.GetString(1)); // column index 1 = name
        }
        catch { /* table absent in this version */ }
        return cols;
    }

    private static async Task<int> CountTableAsync(
        SqliteConnection conn, string table, HashSet<string> cols)
    {
        try
        {
            using var cmd = conn.CreateCommand();
            var where = BuildVisibilityFilter(cols);
            cmd.CommandText = $"SELECT COUNT(*) FROM [{table}]{where}";
            return Convert.ToInt32(await cmd.ExecuteScalarAsync());
        }
        catch { return 0; }
    }

    private static SqliteConnection OpenBackupConnection(string path, string? password)
    {
        var conn = new SqliteConnection(CreateBackupConnectionString(path));
        conn.Open();
        if (!string.IsNullOrEmpty(password))
        {
            using var cmd = conn.CreateCommand();
            cmd.CommandText = $"PRAGMA key = '{password}';";
            cmd.ExecuteNonQuery();
        }
        return conn;
    }

    private static string CreateBackupConnectionString(string path)
    {
        SqliteConnectionStringBuilder builder = new()
        {
            DataSource = path,
            Mode = SqliteOpenMode.ReadOnly,
            Pooling = false
        };
        return builder.ToString();
    }

    // Reader helpers — raw SQLite stores Guids/dates as TEXT

    private static Guid ReadGuid(SqliteDataReader r, int i)
        => Guid.TryParse(r.IsDBNull(i) ? null : r.GetString(i), out var g) ? g : Guid.Empty;

    private static DateTime ReadDateTime(SqliteDataReader r, int i)
        => r.IsDBNull(i) ? DateTime.MinValue : DateTime.Parse(r.GetString(i));

    private static string ReadStr(SqliteDataReader r, int i)
        => r.IsDBNull(i) ? string.Empty : r.GetString(i);

    private static decimal ReadDecimal(SqliteDataReader r, int i)
        => r.IsDBNull(i) ? 0m : r.GetDecimal(i);

    // -------------------------------------------------------------------------
    // Preview — raw SQL against backup, no EF model, schema-version tolerant
    // -------------------------------------------------------------------------

    /// <summary>
    /// Loads a read-only preview from a backup database.
    /// Uses raw SQL so it works across schema versions — only accesses columns
    /// that are known to exist, falling back to defaults when columns are absent.
    /// </summary>
    public async Task<DatabasePreviewData> GetPreviewDataAsync(string backupFileName, string? password)
    {
        var backupPath = await GetBackupFilePathAsync(backupFileName);
        if (!File.Exists(backupPath))
            throw new FileNotFoundException($"Backup file not found: {backupFileName}");

        using var conn = OpenBackupConnection(backupPath, password);

        // Discover what columns actually exist in this backup version
        var propCols  = await GetTableColumnsAsync(conn, "Properties");
        var tenCols   = await GetTableColumnsAsync(conn, "Tenants");
        var leaseCols = await GetTableColumnsAsync(conn, "Leases");
        var invCols   = await GetTableColumnsAsync(conn, "Invoices");
        var payCols   = await GetTableColumnsAsync(conn, "Payments");
        var repCols   = await GetTableColumnsAsync(conn, "Repairs");
        var docCols   = await GetTableColumnsAsync(conn, "Documents");
        var calCols   = await GetTableColumnsAsync(conn, "CalendarEvents");
        var insCols   = await GetTableColumnsAsync(conn, "Inspections");
        var sdCols    = await GetTableColumnsAsync(conn, "SecurityDeposits");
        var noteCols  = await GetTableColumnsAsync(conn, "Notes");
        var notiCols  = await GetTableColumnsAsync(conn, "Notifications");

        var data = new DatabasePreviewData
        {
            PropertyCount        = await CountTableAsync(conn, "Properties",          propCols),
            TenantCount          = await CountTableAsync(conn, "Tenants",             tenCols),
            LeaseCount           = await CountTableAsync(conn, "Leases",              leaseCols),
            InvoiceCount         = await CountTableAsync(conn, "Invoices",            invCols),
            PaymentCount         = await CountTableAsync(conn, "Payments",            payCols),
            RepairCount          = await CountTableAsync(conn, "Repairs",             repCols),
            DocumentCount        = await CountTableAsync(conn, "Documents",           docCols),
            CalendarEventCount   = await CountTableAsync(conn, "CalendarEvents",      calCols),
            InspectionCount      = await CountTableAsync(conn, "Inspections",         insCols),
            SecurityDepositCount = await CountTableAsync(conn, "SecurityDeposits",    sdCols),
            NoteCount            = await CountTableAsync(conn, "Notes",               noteCols),
            NotificationCount    = await CountTableAsync(conn, "Notifications",       notiCols),
        };
        data.Tables = await ReadTableInventoryAsync(conn);

        if (propCols.IsSupersetOf(PropertyRequiredCols))
            data.Properties = await ReadPropertiesPreviewAsync(conn, propCols);

        if (tenCols.IsSupersetOf(TenantRequiredCols))
            data.Tenants = await ReadTenantsPreviewAsync(conn, tenCols);

        if (leaseCols.IsSupersetOf(LeaseRequiredCols))
            data.Leases = await ReadLeasesPreviewAsync(conn, leaseCols);

        if (invCols.IsSupersetOf(InvoiceRequiredCols))
            data.Invoices = await ReadInvoicesPreviewAsync(conn, invCols);

        if (payCols.IsSupersetOf(PaymentRequiredCols))
            data.Payments = await ReadPaymentsPreviewAsync(conn, payCols);

        if (repCols.IsSupersetOf(RepairRequiredCols))
            data.Repairs = await ReadRepairsPreviewAsync(conn, repCols);

        if (calCols.IsSupersetOf(CalendarEventRequiredCols))
            data.CalendarEvents = await ReadCalendarEventsPreviewAsync(conn, calCols);

        if (insCols.IsSupersetOf(InspectionRequiredCols))
            data.Inspections = await ReadInspectionsPreviewAsync(conn, insCols);

        if (sdCols.IsSupersetOf(SecurityDepositRequiredCols))
            data.SecurityDeposits = await ReadSecurityDepositsPreviewAsync(conn, sdCols);

        if (noteCols.IsSupersetOf(NoteRequiredCols))
            data.Notes = await ReadNotesPreviewAsync(conn, noteCols);

        if (notiCols.IsSupersetOf(NotificationRequiredCols))
            data.Notifications = await ReadNotificationsPreviewAsync(conn, notiCols);

        _logger.LogInformation(
            "Preview loaded from {File}: {P} props, {T} tenants, {L} leases, {I} invoices, {Pay} payments, {R} repairs, {Cal} calendar, {Ins} inspections, {Sd} deposits, {N} notes, {Not} notifications",
            backupFileName,
            data.PropertyCount, data.TenantCount, data.LeaseCount,
            data.InvoiceCount, data.PaymentCount, data.RepairCount,
            data.CalendarEventCount, data.InspectionCount,
            data.SecurityDepositCount, data.NoteCount, data.NotificationCount);

        return data;
    }

    private static async Task<List<DatabaseTablePreview>> ReadTableInventoryAsync(SqliteConnection conn)
    {
        var tables = new List<DatabaseTablePreview>();
        using (var tableCommand = conn.CreateCommand())
        {
            tableCommand.CommandText =
                """
                SELECT name
                FROM sqlite_master
                WHERE type = 'table'
                  AND name NOT LIKE 'sqlite_%'
                ORDER BY name
                """;
            using var tableReader = await tableCommand.ExecuteReaderAsync();
            while (await tableReader.ReadAsync())
            {
                tables.Add(new DatabaseTablePreview
                {
                    TableName = tableReader.GetString(0),
                    IsSystemTable = tableReader.GetString(0).StartsWith("__EF", StringComparison.OrdinalIgnoreCase)
                });
            }
        }

        foreach (var table in tables)
        {
            var columns = await GetTableColumnsAsync(conn, table.TableName);
            table.Columns = columns.OrderBy(x => x, StringComparer.OrdinalIgnoreCase).ToList();

            using var countCommand = conn.CreateCommand();
            countCommand.CommandText = $"SELECT COUNT(*) FROM [{table.TableName.Replace("]", "]]")}]";
            table.RowCount = Convert.ToInt32(await countCommand.ExecuteScalarAsync());

            using var rowCommand = conn.CreateCommand();
            rowCommand.CommandText = $"SELECT * FROM [{table.TableName.Replace("]", "]]")}] LIMIT 25";
            using var reader = await rowCommand.ExecuteReaderAsync();
            while (await reader.ReadAsync())
            {
                var row = new Dictionary<string, string?>(StringComparer.OrdinalIgnoreCase);
                for (int index = 0; index < reader.FieldCount; index++)
                {
                    row[reader.GetName(index)] = FormatPreviewValue(reader, index);
                }
                table.Rows.Add(row);
            }
        }

        return tables;
    }

    private static string? FormatPreviewValue(SqliteDataReader reader, int index)
    {
        if (reader.IsDBNull(index))
            return null;

        if (reader.GetFieldType(index) == typeof(byte[]))
        {
            var bytes = (byte[])reader.GetValue(index);
            return $"[BLOB: {bytes.Length:N0} bytes]";
        }

        var value = Convert.ToString(
            reader.GetValue(index),
            System.Globalization.CultureInfo.InvariantCulture);
        return value is { Length: > 500 }
            ? $"{value[..500]}…"
            : value;
    }

    private static async Task<List<PropertyPreview>> ReadPropertiesPreviewAsync(
        SqliteConnection conn, HashSet<string> cols)
    {
        var list = new List<PropertyPreview>();
        var del  = BuildVisibilityFilter(cols);
        var rent = cols.Contains("MonthlyRent") ? ", MonthlyRent" : "";
        using var cmd = conn.CreateCommand();
        cmd.CommandText = $"SELECT Id, Address, City, State, ZipCode, PropertyType, Status{rent} FROM [Properties]{del} ORDER BY Address LIMIT 100";
        using var r = await cmd.ExecuteReaderAsync();
        while (await r.ReadAsync())
            list.Add(new PropertyPreview
            {
                Id           = ReadGuid(r, 0),
                Address      = ReadStr(r, 1),
                City         = ReadStr(r, 2),
                State        = ReadStr(r, 3),
                ZipCode      = ReadStr(r, 4),
                PropertyType = ReadStr(r, 5),
                Status       = ReadStr(r, 6),
                MonthlyRent  = cols.Contains("MonthlyRent") ? ReadDecimal(r, 7) : 0m
            });
        return list;
    }

    private static async Task<List<TenantPreview>> ReadTenantsPreviewAsync(
        SqliteConnection conn, HashSet<string> cols)
    {
        var list    = new List<TenantPreview>();
        var del     = BuildVisibilityFilter(cols);
        var phone   = cols.Contains("PhoneNumber") ? ", PhoneNumber" : "";
        var created = cols.Contains("CreatedOn")   ? ", CreatedOn"   : "";
        using var cmd = conn.CreateCommand();
        cmd.CommandText = $"SELECT Id, FirstName, LastName, Email{phone}{created} FROM [Tenants]{del} ORDER BY LastName, FirstName LIMIT 100";
        using var r = await cmd.ExecuteReaderAsync();
        while (await r.ReadAsync())
        {
            int idx = 4;
            list.Add(new TenantPreview
            {
                Id        = ReadGuid(r, 0),
                FirstName = ReadStr(r, 1),
                LastName  = ReadStr(r, 2),
                Email     = ReadStr(r, 3),
                Phone     = cols.Contains("PhoneNumber") ? ReadStr(r, idx++) : string.Empty,
                CreatedOn = cols.Contains("CreatedOn")   ? ReadDateTime(r, idx++) : DateTime.MinValue
            });
        }
        return list;
    }

    private static async Task<List<LeasePreview>> ReadLeasesPreviewAsync(
        SqliteConnection conn, HashSet<string> cols)
    {
        var list = new List<LeasePreview>();
        var del  = BuildVisibilityFilter(cols, "l.");
        using var cmd = conn.CreateCommand();
        // LEFT JOIN for display names — COALESCE guards against missing related rows
        cmd.CommandText = $@"
            SELECT l.Id, l.StartDate, l.EndDate, l.MonthlyRent, l.Status,
                   COALESCE(p.Address, 'Unknown') AS PropertyAddress,
                   COALESCE(t.FirstName || ' ' || t.LastName, 'Unknown') AS TenantName
            FROM [Leases] l
            LEFT JOIN [Properties] p ON l.PropertyId = p.Id
            LEFT JOIN [Tenants] t    ON l.TenantId   = t.Id
            {del}
            ORDER BY l.StartDate DESC LIMIT 100";
        using var r = await cmd.ExecuteReaderAsync();
        while (await r.ReadAsync())
            list.Add(new LeasePreview
            {
                Id              = ReadGuid(r, 0),
                StartDate       = ReadDateTime(r, 1),
                EndDate         = ReadDateTime(r, 2),
                MonthlyRent     = ReadDecimal(r, 3),
                Status          = ReadStr(r, 4),
                PropertyAddress = ReadStr(r, 5),
                TenantName      = ReadStr(r, 6)
            });
        return list;
    }

    private static async Task<List<InvoicePreview>> ReadInvoicesPreviewAsync(
        SqliteConnection conn, HashSet<string> cols)
    {
        var list = new List<InvoicePreview>();
        var del  = BuildVisibilityFilter(cols, "i.");
        using var cmd = conn.CreateCommand();
        cmd.CommandText = $@"
            SELECT i.Id, i.InvoiceNumber, i.DueOn, i.Amount, i.Status,
                   COALESCE(p.Address, 'Unknown') AS PropertyAddress,
                   COALESCE(t.FirstName || ' ' || t.LastName, 'Unknown') AS TenantName
            FROM [Invoices] i
            LEFT JOIN [Leases]     l ON i.LeaseId    = l.Id
            LEFT JOIN [Properties] p ON l.PropertyId = p.Id
            LEFT JOIN [Tenants]    t ON l.TenantId   = t.Id
            {del}
            ORDER BY i.DueOn DESC LIMIT 100";
        using var r = await cmd.ExecuteReaderAsync();
        while (await r.ReadAsync())
            list.Add(new InvoicePreview
            {
                Id              = ReadGuid(r, 0),
                InvoiceNumber   = ReadStr(r, 1),
                DueOn           = ReadDateTime(r, 2),
                Amount          = ReadDecimal(r, 3),
                Status          = ReadStr(r, 4),
                PropertyAddress = ReadStr(r, 5),
                TenantName      = ReadStr(r, 6)
            });
        return list;
    }

    private static async Task<List<PaymentPreview>> ReadPaymentsPreviewAsync(
        SqliteConnection conn, HashSet<string> cols)
    {
        var list = new List<PaymentPreview>();
        var del  = BuildVisibilityFilter(cols, "p.");
        using var cmd = conn.CreateCommand();
        cmd.CommandText = $@"
            SELECT p.Id, p.PaymentNumber, p.PaidOn, p.Amount, p.PaymentMethod,
                   COALESCE(i.InvoiceNumber, 'Unknown') AS InvoiceNumber
            FROM [Payments] p
            LEFT JOIN [Invoices] i ON p.InvoiceId = i.Id
            {del}
            ORDER BY p.PaidOn DESC LIMIT 100";
        using var r = await cmd.ExecuteReaderAsync();
        while (await r.ReadAsync())
            list.Add(new PaymentPreview
            {
                Id            = ReadGuid(r, 0),
                PaymentNumber = ReadStr(r, 1),
                PaidOn        = ReadDateTime(r, 2),
                Amount        = ReadDecimal(r, 3),
                PaymentMethod = ReadStr(r, 4),
                InvoiceNumber = ReadStr(r, 5)
            });
        return list;
    }


    private static async Task<List<RepairPreview>> ReadRepairsPreviewAsync(
        SqliteConnection conn, HashSet<string> cols)
    {
        var list       = new List<RepairPreview>();
        var del        = BuildVisibilityFilter(cols, "r.");
        var repType    = cols.Contains("RepairType")  ? ", r.RepairType"  : "";
        var completed  = cols.Contains("CompletedOn") ? ", r.CompletedOn" : "";
        var cost       = cols.Contains("Cost")        ? ", r.Cost"        : "";
        using var cmd  = conn.CreateCommand();
        cmd.CommandText = $@"
            SELECT r.Id, r.Description{repType}{completed}{cost},
                   COALESCE(p.Address, 'Unknown') AS PropertyAddress
            FROM [Repairs] r
            LEFT JOIN [Properties] p ON r.PropertyId = p.Id
            {del}
            ORDER BY r.Id DESC LIMIT 100";
        using var r2 = await cmd.ExecuteReaderAsync();
        while (await r2.ReadAsync())
        {
            int idx = 1;
            var preview = new RepairPreview
            {
                Id          = ReadGuid(r2, 0),
                Description = ReadStr(r2, idx++),
                RepairType  = cols.Contains("RepairType")  ? ReadStr(r2, idx++)      : string.Empty,
                CompletedOn = cols.Contains("CompletedOn") ? (DateTime?)ReadDateTime(r2, idx++) : null,
                Cost        = cols.Contains("Cost")        ? ReadDecimal(r2, idx++)  : 0m,
                PropertyAddress = ReadStr(r2, idx)
            };
            list.Add(preview);
        }
        return list;
    }

    private static async Task<List<CalendarEventPreview>> ReadCalendarEventsPreviewAsync(
        SqliteConnection conn, HashSet<string> cols)
    {
        var list = new List<CalendarEventPreview>();
        var del  = BuildVisibilityFilter(cols);
        using var cmd = conn.CreateCommand();
        cmd.CommandText = $"SELECT Id, Title, StartOn, EventType, Status FROM [CalendarEvents]{del} ORDER BY StartOn DESC LIMIT 100";
        using var r = await cmd.ExecuteReaderAsync();
        while (await r.ReadAsync())
            list.Add(new CalendarEventPreview
            {
                Id        = ReadGuid(r, 0),
                Title     = ReadStr(r, 1),
                StartOn   = ReadDateTime(r, 2),
                EventType = ReadStr(r, 3),
                Status    = ReadStr(r, 4)
            });
        return list;
    }

    private static async Task<List<InspectionPreview>> ReadInspectionsPreviewAsync(
        SqliteConnection conn, HashSet<string> cols)
    {
        var list   = new List<InspectionPreview>();
        var del    = BuildVisibilityFilter(cols, "i.");
        var inspBy = cols.Contains("InspectedBy") ? ", i.InspectedBy" : "";
        using var cmd = conn.CreateCommand();
        cmd.CommandText = $@"
            SELECT i.Id, i.CompletedOn, i.InspectionType{inspBy},
                   COALESCE(p.Address, 'Unknown') AS PropertyAddress
            FROM [Inspections] i
            LEFT JOIN [Properties] p ON i.PropertyId = p.Id
            {del}
            ORDER BY i.CompletedOn DESC LIMIT 100";
        using var r = await cmd.ExecuteReaderAsync();
        while (await r.ReadAsync())
        {
            int idx = 3;
            list.Add(new InspectionPreview
            {
                Id              = ReadGuid(r, 0),
                CompletedOn     = ReadDateTime(r, 1),
                InspectionType  = ReadStr(r, 2),
                InspectedBy     = cols.Contains("InspectedBy") ? ReadStr(r, idx++) : null,
                PropertyAddress = ReadStr(r, idx)
            });
        }
        return list;
    }



    private static async Task<List<SecurityDepositPreview>> ReadSecurityDepositsPreviewAsync(
        SqliteConnection conn, HashSet<string> cols)
    {
        var list = new List<SecurityDepositPreview>();
        var del  = BuildVisibilityFilter(cols, "sd.");
        using var cmd = conn.CreateCommand();
        cmd.CommandText = $@"
            SELECT sd.Id, sd.Amount, sd.DateReceived, sd.PaymentMethod, sd.Status,
                   COALESCE(t.FirstName || ' ' || t.LastName, 'Unknown') AS TenantName
            FROM [SecurityDeposits] sd
            LEFT JOIN [Tenants] t ON sd.TenantId = t.Id
            {del}
            ORDER BY sd.DateReceived DESC LIMIT 100";
        using var r = await cmd.ExecuteReaderAsync();
        while (await r.ReadAsync())
            list.Add(new SecurityDepositPreview
            {
                Id            = ReadGuid(r, 0),
                Amount        = ReadDecimal(r, 1),
                DateReceived  = ReadDateTime(r, 2),
                PaymentMethod = ReadStr(r, 3),
                Status        = ReadStr(r, 4),
                TenantName    = ReadStr(r, 5)
            });
        return list;
    }

    private static async Task<List<NotePreview>> ReadNotesPreviewAsync(
        SqliteConnection conn, HashSet<string> cols)
    {
        var list    = new List<NotePreview>();
        var del     = BuildVisibilityFilter(cols);
        var created = cols.Contains("CreatedOn") ? ", CreatedOn" : "";
        using var cmd = conn.CreateCommand();
        cmd.CommandText = $"SELECT Id, EntityType, SUBSTR(Content, 1, 120){created} FROM [Notes]{del} ORDER BY Id DESC LIMIT 100";
        using var r = await cmd.ExecuteReaderAsync();
        while (await r.ReadAsync())
        {
            int idx = 3;
            list.Add(new NotePreview
            {
                Id         = ReadGuid(r, 0),
                EntityType = ReadStr(r, 1),
                Content    = ReadStr(r, 2),
                CreatedOn  = cols.Contains("CreatedOn") ? (DateTime?)ReadDateTime(r, idx) : null
            });
        }
        return list;
    }

    private static async Task<List<NotificationPreview>> ReadNotificationsPreviewAsync(
        SqliteConnection conn, HashSet<string> cols)
    {
        var list = new List<NotificationPreview>();
        var del  = BuildVisibilityFilter(cols);
        using var cmd = conn.CreateCommand();
        cmd.CommandText = $"SELECT Id, Title, Type, Category, SentOn FROM [Notifications]{del} ORDER BY SentOn DESC LIMIT 100";
        using var r = await cmd.ExecuteReaderAsync();
        while (await r.ReadAsync())
            list.Add(new NotificationPreview
            {
                Id       = ReadGuid(r, 0),
                Title    = ReadStr(r, 1),
                Type     = ReadStr(r, 2),
                Category = ReadStr(r, 3),
                SentOn   = ReadDateTime(r, 4)
            });
        return list;
    }

    // -------------------------------------------------------------------------
    // Import — two separate connections (backup=read, active=write)
    // -------------------------------------------------------------------------

    /// <summary>
    /// Imports records from a backup into the active database.
    /// Opens a separate read connection to the backup (same as preview) to avoid
    /// ATTACH complications with WAL/shared-cache active connections.
    /// Only inserts rows that don't already exist (matched by Id).
    /// Only columns present in BOTH the backup AND the current schema are copied;
    /// new columns receive their active-DB defaults.
    /// Rows explicitly marked as sample data are excluded.
    /// OrganizationId is always overridden to the active organization.
    /// </summary>
    public async Task<ImportResult> ImportFromPreviewAsync(string backupFileName, string? password)
    {
        var result = new ImportResult();
        try
        {
            var backupPath = await GetBackupFilePathAsync(backupFileName);
            if (!File.Exists(backupPath))
            {
                result.Message = $"Backup file not found: {backupFileName}";
                return result;
            }

            var orgIdGuid = await _userContext.GetActiveOrganizationIdAsync();
            if (orgIdGuid == null)
            {
                result.Message = "No active organization found. Please ensure you are logged in.";
                return result;
            }
            var orgId      = orgIdGuid.Value.ToString("D").ToUpperInvariant();
            var userId     = await _userContext.GetUserIdAsync() ?? string.Empty;

            // Open backup with a separate connection — same as GetPreviewDataAsync
            using var backupConn = OpenBackupConnection(backupPath, password);

            var activeConn = (SqliteConnection)_activeContext.Database.GetDbConnection();
            if (activeConn.State != System.Data.ConnectionState.Open)
                await activeConn.OpenAsync();

            // Disable FK constraints for the duration of the import so that
            // cross-version backups with slightly different schemas and
            // OrganizationId overrides don't trigger FK violations.
            using (var fkOff = activeConn.CreateCommand())
            {
                fkOff.CommandText = "PRAGMA foreign_keys = OFF;";
                await fkOff.ExecuteNonQueryAsync();
            }

            using var tx = activeConn.BeginTransaction();
            try
            {
                // Import in FK dependency order
                result.PropertiesImported          = await ImportTableAsync(backupConn, activeConn, "Properties",          PropertyRequiredCols,    orgId, userId, result);
                result.TenantsImported             = await ImportTableAsync(backupConn, activeConn, "Tenants",             TenantRequiredCols,      orgId, userId, result);
                result.LeasesImported              = await ImportTableAsync(backupConn, activeConn, "Leases",              LeaseRequiredCols,       orgId, userId, result);
                result.InvoicesImported            = await ImportTableAsync(backupConn, activeConn, "Invoices",            InvoiceRequiredCols,     orgId, userId, result);
                result.PaymentsImported            = await ImportTableAsync(backupConn, activeConn, "Payments",            PaymentRequiredCols,     orgId, userId, result);
                result.RepairsImported             = await ImportTableAsync(backupConn, activeConn, "Repairs",             RepairRequiredCols,      orgId, userId, result);
                result.DocumentsImported           = await ImportTableAsync(backupConn, activeConn, "Documents",           DocumentRequiredCols,       orgId, userId, result);
                result.CalendarEventsImported      = await ImportTableAsync(backupConn, activeConn, "CalendarEvents",      CalendarEventRequiredCols,  orgId, userId, result);
                result.InspectionsImported         = await ImportTableAsync(backupConn, activeConn, "Inspections",         InspectionRequiredCols,     orgId, userId, result);
                result.SecurityDepositsImported    = await ImportTableAsync(backupConn, activeConn, "SecurityDeposits",    SecurityDepositRequiredCols, orgId, userId, result);
                result.NotesImported               = await ImportTableAsync(backupConn, activeConn, "Notes",               NoteRequiredCols,           orgId, userId, result);
                result.NotificationsImported       = await ImportNotificationsAsync(backupConn, activeConn, NotificationRequiredCols, orgId, userId, result);

                foreach (var spec in AdditionalImportSpecs)
                {
                    result.AdditionalTableCounts[spec.TableName] =
                        await ImportTableAsync(
                            backupConn,
                            activeConn,
                            spec.TableName,
                            spec.RequiredColumns,
                            orgId,
                            userId,
                            result);
                }

                tx.Commit();
            }
            catch
            {
                tx.Rollback();
                throw;
            }
            finally
            {
                // Re-enable FK constraints
                using var fkOn = activeConn.CreateCommand();
                fkOn.CommandText = "PRAGMA foreign_keys = ON;";
                await fkOn.ExecuteNonQueryAsync();
            }

            result.Success = true;
            result.Message = $"Import complete. {result.TotalImported} records imported"
                + (result.SampleDataSkipped > 0
                    ? $"; {result.SampleDataSkipped} sample-data records excluded."
                    : ".");
            _logger.LogInformation("Import from {File} complete: {Total} records", backupFileName, result.TotalImported);
        }
        catch (Exception ex)
        {
            result.Success  = false;
            result.Message  = $"Import failed: {ex.Message}";
            result.Errors.Add(ex.ToString());
            _logger.LogError(ex, "Import from {File} failed", backupFileName);
        }

        return result;
    }

    /// <summary>
    /// Copies rows from backupConn into activeConn for the given table.
    /// Applies <see cref="ColumnAliases"/> so renamed columns (e.g.
    /// <c>IsAvailable</c> → <c>IsActive</c>) are correctly mapped.
    /// Only columns resolvable in both schemas are copied; columns present only
    /// in the active schema are omitted from the INSERT (SQLite will apply the
    /// column DEFAULT, or the row is skipped via INSERT OR IGNORE if a NOT NULL
    /// constraint cannot be satisfied without a default).
    /// Required columns trigger a warning but never block the import.
    /// OrganizationId is always substituted with the active org.
    /// Returns the number of rows actually inserted.
    /// </summary>

    /// <summary>
    /// Imports Notifications by fanning each source row out to every real user
    /// (all AspNetUsers except the system user) so all users receive the notification.
    /// Each fan-out row gets a freshly generated Id to avoid PK collisions.
    /// </summary>
    private static async Task<int> ImportNotificationsAsync(
        SqliteConnection backupConn,
        SqliteConnection activeConn,
        HashSet<string> requiredCols,
        string orgId,
        string currentUserId,
        ImportResult result)
    {
        List<string> errors = result.Errors;
        try
        {
            // Collect all real user IDs from the active database
            var realUserIds = new List<string>();
            using (var userCmd = activeConn.CreateCommand())
            {
                userCmd.CommandText = $"SELECT Id FROM AspNetUsers WHERE Id != '{ApplicationConstants.SystemUser.Id}'";
                using var userReader = await userCmd.ExecuteReaderAsync();
                while (await userReader.ReadAsync())
                    realUserIds.Add(userReader.GetString(0));
            }

            if (realUserIds.Count == 0)
            {
                errors.Add("Notifications: no real users found in active database — skipping.");
                return 0;
            }

            var backupCols = await GetTableColumnsAsync(backupConn, "Notifications");
            var activeCols = await GetTableColumnsAsync(activeConn, "Notifications");

            var missingRequired = requiredCols
                .Where(rc =>
                    !backupCols.Contains(rc) &&
                    !ColumnAliases.Any(kv =>
                        kv.Value.Equals(rc, StringComparison.OrdinalIgnoreCase) &&
                        backupCols.Contains(kv.Key)))
                .ToList();
            if (missingRequired.Count > 0)
                errors.Add($"Notifications: warning — required columns not found in backup: {string.Join(", ", missingRequired)}");

            // Always-overridden cols (RecipientUserId handled separately per fan-out row)
            var overrideCols = new HashSet<string>(StringComparer.OrdinalIgnoreCase)
                { "Id", "OrganizationId", "CreatedBy", "LastModifiedBy", "RecipientUserId" };

            var colMapping = new List<(string BackupCol, string ActiveCol)>();
            foreach (var bc in backupCols)
            {
                if (overrideCols.Contains(bc)) continue;
                var ac = ColumnAliases.TryGetValue(bc, out var aliased) ? aliased : bc;
                if (activeCols.Contains(ac) && !overrideCols.Contains(ac))
                    colMapping.Add((bc, ac));
            }
            colMapping = colMapping.OrderBy(x => x.ActiveCol, StringComparer.OrdinalIgnoreCase).ToList();

            var readCols        = colMapping.Select(x => x.BackupCol).ToArray();
            var insertDataCols  = colMapping.Select(x => x.ActiveCol).ToArray();
            var selectColList   = string.Join(", ", readCols.Select(c => $"[{c}]"));
            var sampleRowsSkipped = await CountImportSampleRowsAsync(backupConn, "Notifications", backupCols);
            result.SampleDataSkipped += sampleRowsSkipped;
            var delFilter = BuildImportVisibilityFilter(backupCols);

            // Read source rows
            var rows = new List<object?[]>();
            using (var readCmd = backupConn.CreateCommand())
            {
                readCmd.CommandText = selectColList.Length > 0
                    ? $"SELECT {selectColList} FROM [Notifications]{delFilter}"
                    : $"SELECT 1 FROM [Notifications]{delFilter}";
                using var reader = await readCmd.ExecuteReaderAsync();
                while (await reader.ReadAsync())
                {
                    var row = new object?[readCols.Length];
                    for (int i = 0; i < readCols.Length; i++)
                        row[i] = reader.IsDBNull(i) ? null : reader.GetValue(i);
                    rows.Add(row);
                }
            }

            if (rows.Count == 0) return 0;

            // Build INSERT: Id, RecipientUserId, OrganizationId, CreatedBy, LastModifiedBy, then data cols
            var allInsertCols = new[] { "Id", "RecipientUserId", "OrganizationId", "CreatedBy", "LastModifiedBy" }
                .Concat(insertDataCols)
                .Where(c => activeCols.Contains(c))
                .ToArray();
            var colList   = string.Join(", ", allInsertCols.Select(c => $"[{c}]"));
            var paramList = string.Join(", ", allInsertCols.Select(c =>
                c.Equals("Id",              StringComparison.OrdinalIgnoreCase) ? "@newId" :
                c.Equals("RecipientUserId", StringComparison.OrdinalIgnoreCase) ? "@recipientId" :
                c.Equals("OrganizationId",  StringComparison.OrdinalIgnoreCase) ? "@orgId" :
                c.Equals("CreatedBy",       StringComparison.OrdinalIgnoreCase) ? "@currentUser" :
                c.Equals("LastModifiedBy",  StringComparison.OrdinalIgnoreCase) ? "@currentUser" :
                $"@c_{c}"));

            using var writeCmd = activeConn.CreateCommand();
            writeCmd.CommandText = $"INSERT OR IGNORE INTO [Notifications] ({colList}) VALUES ({paramList})";
            writeCmd.Parameters.Add(new SqliteParameter("@newId",      DBNull.Value));
            writeCmd.Parameters.Add(new SqliteParameter("@recipientId",DBNull.Value));
            writeCmd.Parameters.AddWithValue("@orgId",       orgId);
            writeCmd.Parameters.AddWithValue("@currentUser", currentUserId);
            foreach (var ac in insertDataCols)
                writeCmd.Parameters.Add(new SqliteParameter($"@c_{ac}", DBNull.Value));

            int count = 0;
            foreach (var row in rows)
            {
                // Set data column values once (shared across all user fan-outs)
                for (int i = 0; i < insertDataCols.Length; i++)
                {
                    var val = row[i];
                    if (val is string s && Guid.TryParse(s, out var g))
                        val = g.ToString("D").ToUpperInvariant();
                    writeCmd.Parameters[$"@c_{insertDataCols[i]}"].Value = val ?? DBNull.Value;
                }

                // Fan out: insert one row per real user
                foreach (var uid in realUserIds)
                {
                    writeCmd.Parameters["@newId"].Value       = Guid.NewGuid().ToString("D").ToUpperInvariant();
                    writeCmd.Parameters["@recipientId"].Value = uid;
                    count += await writeCmd.ExecuteNonQueryAsync();
                }
            }

            return count;
        }
        catch (Exception ex)
        {
            errors.Add($"Notifications: {ex.Message}");
            return 0;
        }
    }
    private static string BuildVisibilityFilter(IReadOnlySet<string> columns, string qualifier = "")
    {
        List<string> predicates = new();
        if (columns.Contains("IsArchived"))
            predicates.Add($"{qualifier}IsArchived = 0");
        if (columns.Contains("IsDeleted"))
            predicates.Add($"{qualifier}IsDeleted = 0");

        return predicates.Count == 0
            ? string.Empty
            : $" WHERE {string.Join(" AND ", predicates)}";
    }

    private static string BuildImportVisibilityFilter(IReadOnlySet<string> columns)
    {
        List<string> predicates = new();
        if (columns.Contains("IsArchived"))
            predicates.Add("IsArchived = 0");
        if (columns.Contains("IsDeleted"))
            predicates.Add("IsDeleted = 0");
        if (columns.Contains("IsSampleData"))
            predicates.Add("IsSampleData = 0");
        else if (columns.Contains("CreatedBy"))
            predicates.Add($"COALESCE(CreatedBy, '') <> '{ApplicationConstants.SystemUser.Id}'");

        return predicates.Count == 0
            ? string.Empty
            : $" WHERE {string.Join(" AND ", predicates)}";
    }

    private static async Task<int> CountImportSampleRowsAsync(
        SqliteConnection backupConn,
        string tableName,
        IReadOnlySet<string> columns)
    {
        string predicate;
        if (columns.Contains("IsSampleData"))
            predicate = "IsSampleData = 1";
        else if (columns.Contains("CreatedBy"))
            predicate = $"CreatedBy = '{ApplicationConstants.SystemUser.Id}'";
        else
            return 0;

        using var cmd = backupConn.CreateCommand();
        cmd.CommandText = $"SELECT COUNT(*) FROM [{tableName.Replace("]", "]]")}] WHERE {predicate}";
        return Convert.ToInt32(await cmd.ExecuteScalarAsync());
    }

    private static async Task<int> ImportTableAsync(
        SqliteConnection backupConn,
        SqliteConnection activeConn,
        string tableName,
        HashSet<string> requiredCols,
        string orgId,
        string currentUserId,
        ImportResult result)
    {
        List<string> errors = result.Errors;
        try
        {
            var backupCols = await GetTableColumnsAsync(backupConn, tableName);
            var activeCols = await GetTableColumnsAsync(activeConn, tableName);

            if (backupCols.Count == 0)
                return 0;

            if (activeCols.Count == 0)
            {
                errors.Add($"{tableName}: target table not found in the active database — skipping.");
                return 0;
            }

            // Warn about required columns absent from the backup (checking aliases too)
            // but never skip the table — import whatever is available.
            var missingRequired = requiredCols
                .Where(rc =>
                    !backupCols.Contains(rc) &&
                    !ColumnAliases.Any(kv =>
                        kv.Value.Equals(rc, StringComparison.OrdinalIgnoreCase) &&
                        backupCols.Contains(kv.Key)))
                .ToList();
            if (missingRequired.Count > 0)
                errors.Add($"{tableName}: warning — required columns not found in backup: {string.Join(", ", missingRequired)}");

            // Columns always overridden — never read from backup
            var overrideCols = new HashSet<string>(StringComparer.OrdinalIgnoreCase)
            {
                "OrganizationId",
                "CreatedBy",
                "LastModifiedBy",
                "IsArchived",
                "ArchivedOn",
                "ArchivedBy"
            };
            if (tableName.Equals("Properties", StringComparison.OrdinalIgnoreCase))
            {
                overrideCols.Add("IsActive");
                overrideCols.Add("Status");
            }

            // Build backup→active column mapping, applying ColumnAliases for renamed columns.
            // Only include cols that resolve to a name present in the active schema.
            var colMapping = new List<(string BackupCol, string ActiveCol)>();
            foreach (var bc in backupCols)
            {
                if (bc.Equals("Id", StringComparison.OrdinalIgnoreCase)) continue;
                if (overrideCols.Contains(bc)) continue;
                var ac = ColumnAliases.TryGetValue(bc, out var aliased) ? aliased : bc;
                if (activeCols.Contains(ac) && !overrideCols.Contains(ac))
                    colMapping.Add((bc, ac));
            }
            colMapping = colMapping.OrderBy(x => x.ActiveCol, StringComparer.OrdinalIgnoreCase).ToList();

            var readBackupCols  = colMapping.Select(x => x.BackupCol).ToArray();
            var insertActiveCols = colMapping.Select(x => x.ActiveCol).ToArray();

            // Columns to insert: Id first, then context overrides, then data cols
            var insertOverrides = new List<string> { "OrganizationId" };
            if (activeCols.Contains("CreatedBy"))      insertOverrides.Add("CreatedBy");
            if (activeCols.Contains("LastModifiedBy")) insertOverrides.Add("LastModifiedBy");
            if (activeCols.Contains("IsArchived"))     insertOverrides.Add("IsArchived");
            if (activeCols.Contains("ArchivedOn"))     insertOverrides.Add("ArchivedOn");
            if (activeCols.Contains("ArchivedBy"))     insertOverrides.Add("ArchivedBy");
            if (tableName.Equals("Properties", StringComparison.OrdinalIgnoreCase))
            {
                if (activeCols.Contains("IsActive")) insertOverrides.Add("IsActive");
                if (activeCols.Contains("Status")) insertOverrides.Add("Status");
            }

            var allInsertCols = new[] { "Id" }.Concat(insertOverrides).Concat(insertActiveCols).ToArray();
            var colList   = string.Join(", ", allInsertCols.Select(c => $"[{c}]"));
            var paramList = string.Join(", ", allInsertCols.Select(c =>
                c.Equals("OrganizationId",  StringComparison.OrdinalIgnoreCase) ? "@orgId" :
                c.Equals("CreatedBy",       StringComparison.OrdinalIgnoreCase) ? "@currentUser" :
                c.Equals("LastModifiedBy",  StringComparison.OrdinalIgnoreCase) ? "@currentUser" :
                c.Equals("IsArchived",      StringComparison.OrdinalIgnoreCase) ? "1" :
                c.Equals("ArchivedOn",      StringComparison.OrdinalIgnoreCase) ? "@importedOn" :
                c.Equals("ArchivedBy",      StringComparison.OrdinalIgnoreCase) ? "@currentUser" :
                c.Equals("IsActive",        StringComparison.OrdinalIgnoreCase) ? "0" :
                c.Equals("Status",          StringComparison.OrdinalIgnoreCase) && tableName.Equals("Properties", StringComparison.OrdinalIgnoreCase) ? "@offMarketStatus" :
                c.Equals("Id",              StringComparison.OrdinalIgnoreCase) ? "@c_Id" :
                $"@c_{c}"));

            // SELECT uses backup col names; readCols[0]=Id, readCols[1..]=backup data cols
            var readCols      = new[] { "Id" }.Concat(readBackupCols).ToArray();
            var selectColList = string.Join(", ", readCols.Select(c => $"[{c}]"));
            result.SampleDataSkipped += await CountImportSampleRowsAsync(backupConn, tableName, backupCols);
            var delFilter = BuildImportVisibilityFilter(backupCols);

            // Read all rows from backup
            var rows = new List<object?[]>();
            using (var readCmd = backupConn.CreateCommand())
            {
                readCmd.CommandText = $"SELECT {selectColList} FROM [{tableName}]{delFilter}";
                using var reader = await readCmd.ExecuteReaderAsync();
                while (await reader.ReadAsync())
                {
                    var row = new object?[readCols.Length];
                    for (int i = 0; i < readCols.Length; i++)
                        row[i] = reader.IsDBNull(i) ? null : reader.GetValue(i);
                    rows.Add(row);
                }
            }

            if (rows.Count == 0)
                return 0;

            // Build parameterized INSERT — parameters: @c_Id and @c_{activeColName}
            using var writeCmd = activeConn.CreateCommand();
            writeCmd.CommandText = $"INSERT OR IGNORE INTO [{tableName}] ({colList}) VALUES ({paramList})";
            writeCmd.Parameters.AddWithValue("@orgId", orgId);
            writeCmd.Parameters.AddWithValue("@currentUser", currentUserId);
            writeCmd.Parameters.AddWithValue("@importedOn", DateTime.UtcNow);
            if (tableName.Equals("Properties", StringComparison.OrdinalIgnoreCase))
                writeCmd.Parameters.AddWithValue("@offMarketStatus", ApplicationConstants.PropertyStatuses.OffMarket);
            writeCmd.Parameters.Add(new SqliteParameter("@c_Id", DBNull.Value));
            foreach (var ac in insertActiveCols)
                writeCmd.Parameters.Add(new SqliteParameter($"@c_{ac}", DBNull.Value));

            int count = 0;
            foreach (var row in rows)
            {
                var idVal = row[0];
                if (idVal is string s0 && Guid.TryParse(s0, out var g0))
                    idVal = g0.ToString("D").ToUpperInvariant();
                writeCmd.Parameters["@c_Id"].Value = idVal ?? DBNull.Value;

                // row[1..] maps to insertActiveCols by index
                for (int i = 0; i < insertActiveCols.Length; i++)
                {
                    var val = row[i + 1];
                    if (val is string s && Guid.TryParse(s, out var g))
                        val = g.ToString("D").ToUpperInvariant();
                    writeCmd.Parameters[$"@c_{insertActiveCols[i]}"].Value = val ?? DBNull.Value;
                }
                count += await writeCmd.ExecuteNonQueryAsync();
            }

            return count;
        }
        catch (Exception ex)
        {
            errors.Add($"{tableName}: {ex.Message}");
            return 0;
        }
    }
}
