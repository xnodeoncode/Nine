using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Nine.Infrastructure.Data.Migrations;

/// <inheritdoc />
public partial class _20261228195804_ReplaceMaintenanceRequestsWithRepairs : Migration
{
    /// <inheritdoc />
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropForeignKey(
            name: "FK_Repairs_MaintenanceRequests_MaintenanceRequestId",
            table: "Repairs");

        migrationBuilder.DropTable(
            name: "MaintenanceRequests");

        migrationBuilder.DropIndex(
            name: "IX_Repairs_MaintenanceRequestId",
            table: "Repairs");

        migrationBuilder.DropColumn(
            name: "MaintenanceRequestId",
            table: "Repairs");

        migrationBuilder.AddColumn<Guid>(
            name: "CalendarEventId",
            table: "Repairs",
            type: "TEXT",
            nullable: true);

    }

    /// <inheritdoc />
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropColumn(
            name: "CalendarEventId",
            table: "Repairs");

        migrationBuilder.AddColumn<Guid>(
            name: "MaintenanceRequestId",
            table: "Repairs",
            type: "TEXT",
            nullable: true);

        migrationBuilder.CreateTable(
            name: "MaintenanceRequests",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "TEXT", nullable: false),
                LeaseId = table.Column<Guid>(type: "TEXT", nullable: true),
                PropertyId = table.Column<Guid>(type: "TEXT", nullable: false),
                ActualCost = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                ArchivedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                ArchivedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                AssignedTo = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                CalendarEventId = table.Column<Guid>(type: "TEXT", nullable: true),
                CompletedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                CreatedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                CreatedOn = table.Column<DateTime>(type: "TEXT", nullable: false),
                Description = table.Column<string>(type: "TEXT", maxLength: 2000, nullable: false),
                EstimatedCost = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                IsArchived = table.Column<bool>(type: "INTEGER", nullable: false),
                IsSampleData = table.Column<bool>(type: "INTEGER", nullable: false),
                LastModifiedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                LastModifiedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                OrganizationId = table.Column<Guid>(type: "TEXT", nullable: false),
                Priority = table.Column<string>(type: "TEXT", maxLength: 20, nullable: false),
                RequestType = table.Column<string>(type: "TEXT", maxLength: 50, nullable: false),
                RequestedBy = table.Column<string>(type: "TEXT", maxLength: 500, nullable: false),
                RequestedByEmail = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                RequestedByPhone = table.Column<string>(type: "TEXT", maxLength: 20, nullable: false),
                RequestedOn = table.Column<DateTime>(type: "TEXT", nullable: false),
                ResolutionNotes = table.Column<string>(type: "TEXT", maxLength: 2000, nullable: false),
                ScheduledOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                Status = table.Column<string>(type: "TEXT", maxLength: 20, nullable: false),
                Title = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_MaintenanceRequests", x => x.Id);
                table.ForeignKey(
                    name: "FK_MaintenanceRequests_Leases_LeaseId",
                    column: x => x.LeaseId,
                    principalTable: "Leases",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.SetNull);
                table.ForeignKey(
                    name: "FK_MaintenanceRequests_Properties_PropertyId",
                    column: x => x.PropertyId,
                    principalTable: "Properties",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Restrict);
            });

        migrationBuilder.CreateIndex(
            name: "IX_Repairs_MaintenanceRequestId",
            table: "Repairs",
            column: "MaintenanceRequestId");

        migrationBuilder.CreateIndex(
            name: "IX_MaintenanceRequests_LeaseId",
            table: "MaintenanceRequests",
            column: "LeaseId");

        migrationBuilder.CreateIndex(
            name: "IX_MaintenanceRequests_Priority",
            table: "MaintenanceRequests",
            column: "Priority");

        migrationBuilder.CreateIndex(
            name: "IX_MaintenanceRequests_PropertyId",
            table: "MaintenanceRequests",
            column: "PropertyId");

        migrationBuilder.CreateIndex(
            name: "IX_MaintenanceRequests_RequestedOn",
            table: "MaintenanceRequests",
            column: "RequestedOn");

        migrationBuilder.CreateIndex(
            name: "IX_MaintenanceRequests_Status",
            table: "MaintenanceRequests",
            column: "Status");

        migrationBuilder.AddForeignKey(
            name: "FK_Repairs_MaintenanceRequests_MaintenanceRequestId",
            table: "Repairs",
            column: "MaintenanceRequestId",
            principalTable: "MaintenanceRequests",
            principalColumn: "Id",
            onDelete: ReferentialAction.SetNull);
    }
}
