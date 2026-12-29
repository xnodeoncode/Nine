using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Nine.Infrastructure.Data.Migrations;

/// <inheritdoc />
public partial class _20261228200059_BackfillRepairCalendarEvents : Migration
{
    /// <inheritdoc />
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.Sql(
            """
            INSERT INTO "CalendarEvents" (
                "Id", "Color", "CreatedBy", "CreatedOn", "Description",
                "DurationMinutes", "EventType", "Icon", "IsArchived",
                "IsSampleData", "Location", "OrganizationId", "PropertyId",
                "SourceEntityId", "SourceEntityType", "StartOn", "Status", "Title"
            )
            SELECT
                upper(hex(randomblob(4)) || '-' || hex(randomblob(2)) || '-' ||
                      hex(randomblob(2)) || '-' || hex(randomblob(2)) || '-' ||
                      hex(randomblob(6))),
                '#dc3545',
                COALESCE(r."CreatedBy", '00000000-0000-0000-0000-000000000001'),
                CURRENT_TIMESTAMP,
                TRIM(COALESCE(r."RepairType", '') || ': ' || COALESCE(r."Notes", ''), ': '),
                CASE WHEN r."DurationMinutes" > 0 THEN r."DurationMinutes" ELSE 60 END,
                'Repair',
                'bi-tools',
                r."IsArchived",
                r."IsSampleData",
                COALESCE(p."Address", ''),
                r."OrganizationId",
                r."PropertyId",
                r."Id",
                'Repair',
                COALESCE(r."CompletedOn", r."CreatedOn"),
                CASE WHEN r."CompletedOn" IS NOT NULL THEN 'Completed' ELSE 'In Progress' END,
                'Repair: ' || r."Description"
            FROM "Repairs" r
            LEFT JOIN "Properties" p ON p."Id" = r."PropertyId"
            WHERE NOT EXISTS (
                SELECT 1
                FROM "CalendarEvents" ce
                WHERE ce."SourceEntityType" = 'Repair'
                  AND ce."SourceEntityId" = r."Id"
            );

            UPDATE "Repairs"
            SET "CalendarEventId" = (
                SELECT ce."Id"
                FROM "CalendarEvents" ce
                WHERE ce."SourceEntityType" = 'Repair'
                  AND ce."SourceEntityId" = "Repairs"."Id"
                LIMIT 1
            );
            """);
    }

    /// <inheritdoc />
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.Sql(
            """
            DELETE FROM "CalendarEvents"
            WHERE "SourceEntityType" = 'Repair';
            """);
    }
}
