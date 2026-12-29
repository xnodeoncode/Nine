using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Nine.Infrastructure.Data.Migrations;

/// <inheritdoc />
public partial class _20261228162556_RemoveSoftDeleteFields : Migration
{
    /// <inheritdoc />
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        foreach (string table in LifecycleTablesWithArchiveFields)
        {
            migrationBuilder.Sql(
                $"""
                UPDATE "{table}"
                SET IsArchived = 1,
                    ArchivedOn = COALESCE(ArchivedOn, CURRENT_TIMESTAMP),
                    ArchivedBy = COALESCE(ArchivedBy, '00000000-0000-0000-0000-000000000001')
                WHERE IsDeleted = 1;
                """);
        }

        migrationBuilder.DropIndex(
            name: "IX_UserProfiles_IsDeleted",
            table: "UserProfiles");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "WorkflowAuditLogs");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "UserProfiles");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "Tours");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "Tenants");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "SecurityDeposits");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "SecurityDepositInvestmentPools");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "SecurityDepositDividends");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "Repairs");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "RentalApplications");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "ProspectiveTenants");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "PropertyExpenses");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "Properties");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "Payments");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "OrganizationSMSSettings");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "OrganizationSettings");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "OrganizationEmailSettings");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "Notifications");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "NotificationPreferences");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "Notes");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "MaintenanceRequests");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "Leases");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "LeaseOffers");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "Invoices");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "Inspections");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "ExpensePayments");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "ExpenseDues");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "Documents");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "ChecklistTemplates");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "ChecklistTemplateItems");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "Checklists");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "ChecklistItems");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "CalendarSettings");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "CalendarEvents");

        migrationBuilder.DropColumn(
            name: "IsDeleted",
            table: "ApplicationScreenings");

        migrationBuilder.RenameColumn(
            name: "IsDeleted",
            table: "OrganizationUsers",
            newName: "IsArchived");

        migrationBuilder.RenameColumn(
            name: "IsDeleted",
            table: "Organizations",
            newName: "IsArchived");

        migrationBuilder.AddColumn<string>(
            name: "ArchivedBy",
            table: "OrganizationUsers",
            type: "TEXT",
            nullable: true);

        migrationBuilder.AddColumn<DateTime>(
            name: "ArchivedOn",
            table: "OrganizationUsers",
            type: "TEXT",
            nullable: true);

        migrationBuilder.AddColumn<string>(
            name: "ArchivedBy",
            table: "Organizations",
            type: "TEXT",
            nullable: true);

        migrationBuilder.AddColumn<DateTime>(
            name: "ArchivedOn",
            table: "Organizations",
            type: "TEXT",
            nullable: true);

        migrationBuilder.Sql(
            """
            UPDATE "OrganizationUsers"
            SET ArchivedOn = CURRENT_TIMESTAMP,
                ArchivedBy = '00000000-0000-0000-0000-000000000001'
            WHERE IsArchived = 1;

            UPDATE "Organizations"
            SET ArchivedOn = CURRENT_TIMESTAMP,
                ArchivedBy = '00000000-0000-0000-0000-000000000001'
            WHERE IsArchived = 1;
            """);

        migrationBuilder.CreateIndex(
            name: "IX_UserProfiles_IsArchived",
            table: "UserProfiles",
            column: "IsArchived");
    }

    /// <inheritdoc />
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropIndex(
            name: "IX_UserProfiles_IsArchived",
            table: "UserProfiles");

        migrationBuilder.DropColumn(
            name: "ArchivedBy",
            table: "OrganizationUsers");

        migrationBuilder.DropColumn(
            name: "ArchivedOn",
            table: "OrganizationUsers");

        migrationBuilder.DropColumn(
            name: "ArchivedBy",
            table: "Organizations");

        migrationBuilder.DropColumn(
            name: "ArchivedOn",
            table: "Organizations");

        migrationBuilder.RenameColumn(
            name: "IsArchived",
            table: "OrganizationUsers",
            newName: "IsDeleted");

        migrationBuilder.RenameColumn(
            name: "IsArchived",
            table: "Organizations",
            newName: "IsDeleted");

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "WorkflowAuditLogs",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "UserProfiles",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "Tours",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "Tenants",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "SecurityDeposits",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "SecurityDepositInvestmentPools",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "SecurityDepositDividends",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "Repairs",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "RentalApplications",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "ProspectiveTenants",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "PropertyExpenses",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "Properties",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "Payments",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "OrganizationSMSSettings",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "OrganizationSettings",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "OrganizationEmailSettings",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "Notifications",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "NotificationPreferences",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "Notes",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "MaintenanceRequests",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "Leases",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "LeaseOffers",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "Invoices",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "Inspections",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "ExpensePayments",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "ExpenseDues",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "Documents",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "ChecklistTemplates",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "ChecklistTemplateItems",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "Checklists",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "ChecklistItems",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "CalendarSettings",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "CalendarEvents",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "IsDeleted",
            table: "ApplicationScreenings",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        foreach (string table in LifecycleTablesWithArchiveFields)
        {
            migrationBuilder.Sql(
                $"""UPDATE "{table}" SET IsDeleted = IsArchived;""");
        }

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000001"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000002"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000003"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000004"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000005"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000006"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000007"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000008"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000009"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000010"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000011"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000012"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000013"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000014"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000015"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000016"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000017"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000018"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000019"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000020"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000021"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000022"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000023"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000024"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000025"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000026"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000027"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000028"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000029"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000030"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000031"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplateItems",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0002-000000000032"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplates",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0001-000000000001"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplates",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0001-000000000002"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplates",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0001-000000000003"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.UpdateData(
            table: "ChecklistTemplates",
            keyColumn: "Id",
            keyValue: new Guid("00000000-0000-0000-0001-000000000004"),
            column: "IsDeleted",
            value: false);

        migrationBuilder.CreateIndex(
            name: "IX_UserProfiles_IsDeleted",
            table: "UserProfiles",
            column: "IsDeleted");
    }

    private static readonly string[] LifecycleTablesWithArchiveFields =
    {
        "ApplicationScreenings",
        "CalendarEvents",
        "CalendarSettings",
        "ChecklistItems",
        "ChecklistTemplateItems",
        "ChecklistTemplates",
        "Checklists",
        "Documents",
        "ExpenseDues",
        "ExpensePayments",
        "Inspections",
        "Invoices",
        "LeaseOffers",
        "Leases",
        "MaintenanceRequests",
        "Notes",
        "NotificationPreferences",
        "Notifications",
        "OrganizationEmailSettings",
        "OrganizationSettings",
        "OrganizationSMSSettings",
        "Payments",
        "Properties",
        "PropertyExpenses",
        "ProspectiveTenants",
        "RentalApplications",
        "Repairs",
        "SecurityDepositDividends",
        "SecurityDepositInvestmentPools",
        "SecurityDeposits",
        "Tenants",
        "Tours",
        "UserProfiles",
        "WorkflowAuditLogs"
    };
}
