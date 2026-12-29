using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Nine.Infrastructure.Data.Migrations;

/// <inheritdoc />
public partial class _20261222045224_RemoveEmailSmsNotificationPreferences : Migration
{
    /// <inheritdoc />
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropColumn(
            name: "EmailAddress",
            table: "NotificationPreferences");

        migrationBuilder.DropColumn(
            name: "EmailApplicationStatusChange",
            table: "NotificationPreferences");

        migrationBuilder.DropColumn(
            name: "EmailInspectionScheduled",
            table: "NotificationPreferences");

        migrationBuilder.DropColumn(
            name: "EmailLeaseExpiring",
            table: "NotificationPreferences");

        migrationBuilder.DropColumn(
            name: "EmailMaintenanceUpdate",
            table: "NotificationPreferences");

        migrationBuilder.DropColumn(
            name: "EmailPaymentDue",
            table: "NotificationPreferences");

        migrationBuilder.DropColumn(
            name: "EmailPaymentReceived",
            table: "NotificationPreferences");

        migrationBuilder.DropColumn(
            name: "EnableEmailNotifications",
            table: "NotificationPreferences");

        migrationBuilder.DropColumn(
            name: "EnableSMSNotifications",
            table: "NotificationPreferences");

        migrationBuilder.DropColumn(
            name: "PhoneNumber",
            table: "NotificationPreferences");

        migrationBuilder.DropColumn(
            name: "SMSLeaseExpiringUrgent",
            table: "NotificationPreferences");

        migrationBuilder.DropColumn(
            name: "SMSMaintenanceEmergency",
            table: "NotificationPreferences");

        migrationBuilder.DropColumn(
            name: "SMSPaymentDue",
            table: "NotificationPreferences");
    }

    /// <inheritdoc />
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.AddColumn<string>(
            name: "EmailAddress",
            table: "NotificationPreferences",
            type: "TEXT",
            maxLength: 200,
            nullable: true);

        migrationBuilder.AddColumn<bool>(
            name: "EmailApplicationStatusChange",
            table: "NotificationPreferences",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "EmailInspectionScheduled",
            table: "NotificationPreferences",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "EmailLeaseExpiring",
            table: "NotificationPreferences",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "EmailMaintenanceUpdate",
            table: "NotificationPreferences",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "EmailPaymentDue",
            table: "NotificationPreferences",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "EmailPaymentReceived",
            table: "NotificationPreferences",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "EnableEmailNotifications",
            table: "NotificationPreferences",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "EnableSMSNotifications",
            table: "NotificationPreferences",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<string>(
            name: "PhoneNumber",
            table: "NotificationPreferences",
            type: "TEXT",
            maxLength: 20,
            nullable: true);

        migrationBuilder.AddColumn<bool>(
            name: "SMSLeaseExpiringUrgent",
            table: "NotificationPreferences",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "SMSMaintenanceEmergency",
            table: "NotificationPreferences",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "SMSPaymentDue",
            table: "NotificationPreferences",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);
    }
}
