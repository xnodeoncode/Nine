using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Nine.Infrastructure.Data.Migrations;

/// <inheritdoc />
public partial class _20261222063513_RemoveEmailSmsNotificationFields : Migration
{
    /// <inheritdoc />
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropColumn(
            name: "EmailError",
            table: "Notifications");

        migrationBuilder.DropColumn(
            name: "EmailSent",
            table: "Notifications");

        migrationBuilder.DropColumn(
            name: "EmailSentOn",
            table: "Notifications");

        migrationBuilder.DropColumn(
            name: "SMSError",
            table: "Notifications");

        migrationBuilder.DropColumn(
            name: "SMSSent",
            table: "Notifications");

        migrationBuilder.DropColumn(
            name: "SMSSentOn",
            table: "Notifications");

        migrationBuilder.DropColumn(
            name: "SendEmail",
            table: "Notifications");

        migrationBuilder.DropColumn(
            name: "SendSMS",
            table: "Notifications");
    }

    /// <inheritdoc />
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.AddColumn<string>(
            name: "EmailError",
            table: "Notifications",
            type: "TEXT",
            maxLength: 500,
            nullable: true);

        migrationBuilder.AddColumn<bool>(
            name: "EmailSent",
            table: "Notifications",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<DateTime>(
            name: "EmailSentOn",
            table: "Notifications",
            type: "TEXT",
            nullable: true);

        migrationBuilder.AddColumn<string>(
            name: "SMSError",
            table: "Notifications",
            type: "TEXT",
            maxLength: 500,
            nullable: true);

        migrationBuilder.AddColumn<bool>(
            name: "SMSSent",
            table: "Notifications",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<DateTime>(
            name: "SMSSentOn",
            table: "Notifications",
            type: "TEXT",
            nullable: true);

        migrationBuilder.AddColumn<bool>(
            name: "SendEmail",
            table: "Notifications",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<bool>(
            name: "SendSMS",
            table: "Notifications",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);
    }
}
