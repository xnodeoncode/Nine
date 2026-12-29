using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace Nine.Infrastructure.Data.Migrations;

/// <inheritdoc />
public partial class _20261228185821_RemoveLegacySharedModels : Migration
{
    /// <inheritdoc />
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropTable(
            name: "ApplicationScreenings");

        migrationBuilder.DropTable(
            name: "ChecklistItems");

        migrationBuilder.DropTable(
            name: "ChecklistTemplateItems");

        migrationBuilder.DropTable(
            name: "LeaseOffers");

        migrationBuilder.DropTable(
            name: "OrganizationEmailSettings");

        migrationBuilder.DropTable(
            name: "OrganizationSMSSettings");

        migrationBuilder.DropTable(
            name: "SecurityDepositDividends");

        migrationBuilder.DropTable(
            name: "Tours");

        migrationBuilder.DropTable(
            name: "RentalApplications");

        migrationBuilder.DropTable(
            name: "SecurityDepositInvestmentPools");

        migrationBuilder.DropTable(
            name: "Checklists");

        migrationBuilder.DropTable(
            name: "ProspectiveTenants");

        migrationBuilder.DropTable(
            name: "ChecklistTemplates");

        migrationBuilder.DropIndex(
            name: "IX_SecurityDeposits_InInvestmentPool",
            table: "SecurityDeposits");

        migrationBuilder.DropColumn(
            name: "ProspectiveTenantId",
            table: "Tenants");

        migrationBuilder.DropColumn(
            name: "InInvestmentPool",
            table: "SecurityDeposits");

        migrationBuilder.DropColumn(
            name: "PoolEntryDate",
            table: "SecurityDeposits");

        migrationBuilder.DropColumn(
            name: "PoolExitDate",
            table: "SecurityDeposits");

        migrationBuilder.DropColumn(
            name: "AllowTenantDividendChoice",
            table: "OrganizationSettings");

        migrationBuilder.DropColumn(
            name: "ApplicationExpirationDays",
            table: "OrganizationSettings");

        migrationBuilder.DropColumn(
            name: "ApplicationFeeEnabled",
            table: "OrganizationSettings");

        migrationBuilder.DropColumn(
            name: "DefaultApplicationFee",
            table: "OrganizationSettings");

        migrationBuilder.DropColumn(
            name: "DefaultDividendPaymentMethod",
            table: "OrganizationSettings");

        migrationBuilder.DropColumn(
            name: "DividendDistributionMonth",
            table: "OrganizationSettings");

        migrationBuilder.DropColumn(
            name: "OrganizationSharePercentage",
            table: "OrganizationSettings");

        migrationBuilder.DropColumn(
            name: "SecurityDepositInvestmentEnabled",
            table: "OrganizationSettings");

        migrationBuilder.DropColumn(
            name: "TourNoShowGracePeriodHours",
            table: "OrganizationSettings");

        migrationBuilder.DropColumn(
            name: "DeclinedOn",
            table: "Leases");

        migrationBuilder.DropColumn(
            name: "ExpiresOn",
            table: "Leases");

        migrationBuilder.DropColumn(
            name: "LeaseOfferId",
            table: "Leases");

        migrationBuilder.DropColumn(
            name: "OfferedOn",
            table: "Leases");
    }

    /// <inheritdoc />
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.AddColumn<Guid>(
            name: "ProspectiveTenantId",
            table: "Tenants",
            type: "TEXT",
            nullable: true);

        migrationBuilder.AddColumn<bool>(
            name: "InInvestmentPool",
            table: "SecurityDeposits",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<DateTime>(
            name: "PoolEntryDate",
            table: "SecurityDeposits",
            type: "TEXT",
            nullable: true);

        migrationBuilder.AddColumn<DateTime>(
            name: "PoolExitDate",
            table: "SecurityDeposits",
            type: "TEXT",
            nullable: true);

        migrationBuilder.AddColumn<bool>(
            name: "AllowTenantDividendChoice",
            table: "OrganizationSettings",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<int>(
            name: "ApplicationExpirationDays",
            table: "OrganizationSettings",
            type: "INTEGER",
            nullable: false,
            defaultValue: 0);

        migrationBuilder.AddColumn<bool>(
            name: "ApplicationFeeEnabled",
            table: "OrganizationSettings",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<decimal>(
            name: "DefaultApplicationFee",
            table: "OrganizationSettings",
            type: "TEXT",
            precision: 18,
            scale: 2,
            nullable: false,
            defaultValue: 0m);

        migrationBuilder.AddColumn<string>(
            name: "DefaultDividendPaymentMethod",
            table: "OrganizationSettings",
            type: "TEXT",
            maxLength: 50,
            nullable: false,
            defaultValue: "");

        migrationBuilder.AddColumn<int>(
            name: "DividendDistributionMonth",
            table: "OrganizationSettings",
            type: "INTEGER",
            nullable: false,
            defaultValue: 0);

        migrationBuilder.AddColumn<decimal>(
            name: "OrganizationSharePercentage",
            table: "OrganizationSettings",
            type: "decimal(18,6)",
            precision: 18,
            scale: 6,
            nullable: false,
            defaultValue: 0m);

        migrationBuilder.AddColumn<bool>(
            name: "SecurityDepositInvestmentEnabled",
            table: "OrganizationSettings",
            type: "INTEGER",
            nullable: false,
            defaultValue: false);

        migrationBuilder.AddColumn<int>(
            name: "TourNoShowGracePeriodHours",
            table: "OrganizationSettings",
            type: "INTEGER",
            nullable: false,
            defaultValue: 0);

        migrationBuilder.AddColumn<DateTime>(
            name: "DeclinedOn",
            table: "Leases",
            type: "TEXT",
            nullable: true);

        migrationBuilder.AddColumn<DateTime>(
            name: "ExpiresOn",
            table: "Leases",
            type: "TEXT",
            nullable: true);

        migrationBuilder.AddColumn<Guid>(
            name: "LeaseOfferId",
            table: "Leases",
            type: "TEXT",
            nullable: true);

        migrationBuilder.AddColumn<DateTime>(
            name: "OfferedOn",
            table: "Leases",
            type: "TEXT",
            nullable: true);

        migrationBuilder.CreateTable(
            name: "ChecklistTemplates",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "TEXT", nullable: false),
                ArchivedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                ArchivedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                Category = table.Column<string>(type: "TEXT", maxLength: 50, nullable: false),
                CreatedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                CreatedOn = table.Column<DateTime>(type: "TEXT", nullable: false),
                Description = table.Column<string>(type: "TEXT", maxLength: 500, nullable: true),
                IsArchived = table.Column<bool>(type: "INTEGER", nullable: false),
                IsSampleData = table.Column<bool>(type: "INTEGER", nullable: false),
                IsSystemTemplate = table.Column<bool>(type: "INTEGER", nullable: false),
                LastModifiedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                LastModifiedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                Name = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                OrganizationId = table.Column<Guid>(type: "TEXT", nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_ChecklistTemplates", x => x.Id);
            });

        migrationBuilder.CreateTable(
            name: "OrganizationEmailSettings",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "TEXT", nullable: false),
                OrganizationId = table.Column<Guid>(type: "TEXT", nullable: false),
                ArchivedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                ArchivedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                CreatedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                CreatedOn = table.Column<DateTime>(type: "TEXT", nullable: false),
                DailyCountResetOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                DailyLimit = table.Column<int>(type: "INTEGER", nullable: true),
                EmailsSentThisMonth = table.Column<int>(type: "INTEGER", nullable: false),
                EmailsSentToday = table.Column<int>(type: "INTEGER", nullable: false),
                EnableSsl = table.Column<bool>(type: "INTEGER", nullable: false),
                FromEmail = table.Column<string>(type: "TEXT", maxLength: 200, nullable: true),
                FromName = table.Column<string>(type: "TEXT", maxLength: 200, nullable: true),
                IsArchived = table.Column<bool>(type: "INTEGER", nullable: false),
                IsEmailEnabled = table.Column<bool>(type: "INTEGER", nullable: false),
                IsSampleData = table.Column<bool>(type: "INTEGER", nullable: false),
                IsVerified = table.Column<bool>(type: "INTEGER", nullable: false),
                LastEmailSentOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                LastError = table.Column<string>(type: "TEXT", maxLength: 1000, nullable: true),
                LastErrorOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                LastModifiedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                LastModifiedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                LastVerifiedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                MonthlyCountResetOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                MonthlyLimit = table.Column<int>(type: "INTEGER", nullable: true),
                Password = table.Column<string>(type: "TEXT", nullable: false),
                PlanType = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                ProviderName = table.Column<string>(type: "TEXT", nullable: false),
                SendGridApiKeyEncrypted = table.Column<string>(type: "TEXT", maxLength: 1000, nullable: true),
                SmtpPort = table.Column<int>(type: "INTEGER", nullable: false),
                SmtpServer = table.Column<string>(type: "TEXT", nullable: false),
                StatsLastUpdatedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                Username = table.Column<string>(type: "TEXT", nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_OrganizationEmailSettings", x => x.Id);
                table.ForeignKey(
                    name: "FK_OrganizationEmailSettings_Organizations_OrganizationId",
                    column: x => x.OrganizationId,
                    principalTable: "Organizations",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
            });

        migrationBuilder.CreateTable(
            name: "OrganizationSMSSettings",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "TEXT", nullable: false),
                OrganizationId = table.Column<Guid>(type: "TEXT", nullable: false),
                AccountBalance = table.Column<decimal>(type: "TEXT", precision: 18, scale: 2, nullable: true),
                AccountType = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                ArchivedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                ArchivedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                CostPerSMS = table.Column<decimal>(type: "TEXT", precision: 18, scale: 4, nullable: true),
                CreatedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                CreatedOn = table.Column<DateTime>(type: "TEXT", nullable: false),
                DailyCountResetOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                IsArchived = table.Column<bool>(type: "INTEGER", nullable: false),
                IsSMSEnabled = table.Column<bool>(type: "INTEGER", nullable: false),
                IsSampleData = table.Column<bool>(type: "INTEGER", nullable: false),
                IsVerified = table.Column<bool>(type: "INTEGER", nullable: false),
                LastError = table.Column<string>(type: "TEXT", maxLength: 1000, nullable: true),
                LastModifiedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                LastModifiedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                LastSMSSentOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                LastVerifiedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                MonthlyCountResetOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                ProviderName = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                SMSSentThisMonth = table.Column<int>(type: "INTEGER", nullable: false),
                SMSSentToday = table.Column<int>(type: "INTEGER", nullable: false),
                StatsLastUpdatedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                TwilioAccountSidEncrypted = table.Column<string>(type: "TEXT", maxLength: 1000, nullable: true),
                TwilioAuthTokenEncrypted = table.Column<string>(type: "TEXT", maxLength: 1000, nullable: true),
                TwilioPhoneNumber = table.Column<string>(type: "TEXT", maxLength: 20, nullable: true)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_OrganizationSMSSettings", x => x.Id);
                table.ForeignKey(
                    name: "FK_OrganizationSMSSettings_Organizations_OrganizationId",
                    column: x => x.OrganizationId,
                    principalTable: "Organizations",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
            });

        migrationBuilder.CreateTable(
            name: "ProspectiveTenants",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "TEXT", nullable: false),
                InterestedPropertyId = table.Column<Guid>(type: "TEXT", nullable: true),
                ArchivedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                ArchivedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                CreatedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                CreatedOn = table.Column<DateTime>(type: "TEXT", nullable: false),
                DateOfBirth = table.Column<DateTime>(type: "TEXT", nullable: true),
                DesiredMoveInDate = table.Column<DateTime>(type: "TEXT", nullable: true),
                Email = table.Column<string>(type: "TEXT", maxLength: 200, nullable: false),
                FirstContactedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                FirstName = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                IdentificationNumber = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                IdentificationState = table.Column<string>(type: "TEXT", maxLength: 2, nullable: true),
                IsArchived = table.Column<bool>(type: "INTEGER", nullable: false),
                IsSampleData = table.Column<bool>(type: "INTEGER", nullable: false),
                LastModifiedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                LastModifiedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                LastName = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                Notes = table.Column<string>(type: "TEXT", maxLength: 2000, nullable: true),
                OrganizationId = table.Column<Guid>(type: "TEXT", nullable: false),
                Phone = table.Column<string>(type: "TEXT", maxLength: 20, nullable: false),
                Source = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                Status = table.Column<string>(type: "TEXT", maxLength: 50, nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_ProspectiveTenants", x => x.Id);
                table.ForeignKey(
                    name: "FK_ProspectiveTenants_Properties_InterestedPropertyId",
                    column: x => x.InterestedPropertyId,
                    principalTable: "Properties",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.SetNull);
            });

        migrationBuilder.CreateTable(
            name: "SecurityDepositInvestmentPools",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "TEXT", nullable: false),
                ActiveLeaseCount = table.Column<int>(type: "INTEGER", nullable: false),
                ArchivedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                ArchivedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                CreatedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                CreatedOn = table.Column<DateTime>(type: "TEXT", nullable: false),
                DividendPerLease = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                DividendsCalculatedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                DividendsDistributedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                EndingBalance = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                IsArchived = table.Column<bool>(type: "INTEGER", nullable: false),
                IsSampleData = table.Column<bool>(type: "INTEGER", nullable: false),
                LastModifiedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                LastModifiedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                Notes = table.Column<string>(type: "TEXT", maxLength: 1000, nullable: true),
                OrganizationId = table.Column<Guid>(type: "TEXT", nullable: false),
                OrganizationShare = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                OrganizationSharePercentage = table.Column<decimal>(type: "decimal(18,6)", precision: 18, scale: 6, nullable: false),
                ReturnRate = table.Column<decimal>(type: "decimal(18,6)", precision: 18, scale: 6, nullable: false),
                StartingBalance = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                Status = table.Column<string>(type: "TEXT", maxLength: 50, nullable: false),
                TenantShareTotal = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                TotalEarnings = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                Year = table.Column<int>(type: "INTEGER", nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_SecurityDepositInvestmentPools", x => x.Id);
            });

        migrationBuilder.CreateTable(
            name: "Checklists",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "TEXT", nullable: false),
                ChecklistTemplateId = table.Column<Guid>(type: "TEXT", nullable: false),
                DocumentId = table.Column<Guid>(type: "TEXT", nullable: true),
                LeaseId = table.Column<Guid>(type: "TEXT", nullable: true),
                PropertyId = table.Column<Guid>(type: "TEXT", nullable: true),
                ArchivedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                ArchivedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                ChecklistType = table.Column<string>(type: "TEXT", maxLength: 50, nullable: false),
                CompletedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                CompletedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                CreatedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                CreatedOn = table.Column<DateTime>(type: "TEXT", nullable: false),
                GeneralNotes = table.Column<string>(type: "TEXT", maxLength: 2000, nullable: true),
                IsArchived = table.Column<bool>(type: "INTEGER", nullable: false),
                IsSampleData = table.Column<bool>(type: "INTEGER", nullable: false),
                LastModifiedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                LastModifiedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                Name = table.Column<string>(type: "TEXT", maxLength: 200, nullable: false),
                OrganizationId = table.Column<Guid>(type: "TEXT", nullable: false),
                Status = table.Column<string>(type: "TEXT", maxLength: 50, nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_Checklists", x => x.Id);
                table.ForeignKey(
                    name: "FK_Checklists_ChecklistTemplates_ChecklistTemplateId",
                    column: x => x.ChecklistTemplateId,
                    principalTable: "ChecklistTemplates",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Restrict);
                table.ForeignKey(
                    name: "FK_Checklists_Documents_DocumentId",
                    column: x => x.DocumentId,
                    principalTable: "Documents",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.SetNull);
                table.ForeignKey(
                    name: "FK_Checklists_Leases_LeaseId",
                    column: x => x.LeaseId,
                    principalTable: "Leases",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.SetNull);
                table.ForeignKey(
                    name: "FK_Checklists_Properties_PropertyId",
                    column: x => x.PropertyId,
                    principalTable: "Properties",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Restrict);
            });

        migrationBuilder.CreateTable(
            name: "ChecklistTemplateItems",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "TEXT", nullable: false),
                ChecklistTemplateId = table.Column<Guid>(type: "TEXT", nullable: false),
                AllowsNotes = table.Column<bool>(type: "INTEGER", nullable: false),
                ArchivedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                ArchivedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                CategorySection = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                CreatedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                CreatedOn = table.Column<DateTime>(type: "TEXT", nullable: false),
                IsArchived = table.Column<bool>(type: "INTEGER", nullable: false),
                IsRequired = table.Column<bool>(type: "INTEGER", nullable: false),
                IsSampleData = table.Column<bool>(type: "INTEGER", nullable: false),
                ItemOrder = table.Column<int>(type: "INTEGER", nullable: false),
                ItemText = table.Column<string>(type: "TEXT", maxLength: 500, nullable: false),
                LastModifiedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                LastModifiedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                OrganizationId = table.Column<Guid>(type: "TEXT", nullable: false),
                RequiresValue = table.Column<bool>(type: "INTEGER", nullable: false),
                SectionOrder = table.Column<int>(type: "INTEGER", nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_ChecklistTemplateItems", x => x.Id);
                table.ForeignKey(
                    name: "FK_ChecklistTemplateItems_ChecklistTemplates_ChecklistTemplateId",
                    column: x => x.ChecklistTemplateId,
                    principalTable: "ChecklistTemplates",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
            });

        migrationBuilder.CreateTable(
            name: "RentalApplications",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "TEXT", nullable: false),
                PropertyId = table.Column<Guid>(type: "TEXT", nullable: false),
                ProspectiveTenantId = table.Column<Guid>(type: "TEXT", nullable: false),
                ApplicationFee = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                ApplicationFeePaid = table.Column<bool>(type: "INTEGER", nullable: false),
                ApplicationFeePaidOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                ApplicationFeePaymentMethod = table.Column<string>(type: "TEXT", maxLength: 50, nullable: true),
                AppliedOn = table.Column<DateTime>(type: "TEXT", nullable: false),
                ArchivedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                ArchivedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                CreatedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                CreatedOn = table.Column<DateTime>(type: "TEXT", nullable: false),
                CurrentAddress = table.Column<string>(type: "TEXT", maxLength: 200, nullable: false),
                CurrentCity = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                CurrentRent = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                CurrentState = table.Column<string>(type: "TEXT", maxLength: 2, nullable: false),
                CurrentZipCode = table.Column<string>(type: "TEXT", maxLength: 10, nullable: false),
                DecidedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                DecisionBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                DenialReason = table.Column<string>(type: "TEXT", maxLength: 1000, nullable: true),
                EmployerName = table.Column<string>(type: "TEXT", maxLength: 200, nullable: false),
                EmploymentLengthMonths = table.Column<int>(type: "INTEGER", nullable: false),
                ExpiresOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                IsArchived = table.Column<bool>(type: "INTEGER", nullable: false),
                IsSampleData = table.Column<bool>(type: "INTEGER", nullable: false),
                JobTitle = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                LandlordName = table.Column<string>(type: "TEXT", maxLength: 200, nullable: false),
                LandlordPhone = table.Column<string>(type: "TEXT", maxLength: 20, nullable: false),
                LastModifiedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                LastModifiedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                MonthlyIncome = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                OrganizationId = table.Column<Guid>(type: "TEXT", nullable: false),
                Reference1Name = table.Column<string>(type: "TEXT", maxLength: 200, nullable: false),
                Reference1Phone = table.Column<string>(type: "TEXT", maxLength: 20, nullable: false),
                Reference1Relationship = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                Reference2Name = table.Column<string>(type: "TEXT", maxLength: 200, nullable: true),
                Reference2Phone = table.Column<string>(type: "TEXT", maxLength: 20, nullable: true),
                Reference2Relationship = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                Status = table.Column<string>(type: "TEXT", maxLength: 50, nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_RentalApplications", x => x.Id);
                table.ForeignKey(
                    name: "FK_RentalApplications_Properties_PropertyId",
                    column: x => x.PropertyId,
                    principalTable: "Properties",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Restrict);
                table.ForeignKey(
                    name: "FK_RentalApplications_ProspectiveTenants_ProspectiveTenantId",
                    column: x => x.ProspectiveTenantId,
                    principalTable: "ProspectiveTenants",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Restrict);
            });

        migrationBuilder.CreateTable(
            name: "SecurityDepositDividends",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "TEXT", nullable: false),
                InvestmentPoolId = table.Column<Guid>(type: "TEXT", nullable: false),
                LeaseId = table.Column<Guid>(type: "TEXT", nullable: false),
                SecurityDepositId = table.Column<Guid>(type: "TEXT", nullable: false),
                TenantId = table.Column<Guid>(type: "TEXT", nullable: false),
                ArchivedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                ArchivedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                BaseDividendAmount = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                ChoiceMadeOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                CreatedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                CreatedOn = table.Column<DateTime>(type: "TEXT", nullable: false),
                DividendAmount = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                IsArchived = table.Column<bool>(type: "INTEGER", nullable: false),
                IsSampleData = table.Column<bool>(type: "INTEGER", nullable: false),
                LastModifiedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                LastModifiedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                MailingAddress = table.Column<string>(type: "TEXT", maxLength: 500, nullable: true),
                MonthsInPool = table.Column<int>(type: "INTEGER", nullable: false),
                Notes = table.Column<string>(type: "TEXT", maxLength: 500, nullable: true),
                OrganizationId = table.Column<Guid>(type: "TEXT", nullable: false),
                PaymentMethod = table.Column<string>(type: "TEXT", maxLength: 50, nullable: false),
                PaymentProcessedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                PaymentReference = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                ProrationFactor = table.Column<decimal>(type: "decimal(18,6)", precision: 18, scale: 6, nullable: false),
                Status = table.Column<string>(type: "TEXT", maxLength: 50, nullable: false),
                Year = table.Column<int>(type: "INTEGER", nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_SecurityDepositDividends", x => x.Id);
                table.ForeignKey(
                    name: "FK_SecurityDepositDividends_Leases_LeaseId",
                    column: x => x.LeaseId,
                    principalTable: "Leases",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Restrict);
                table.ForeignKey(
                    name: "FK_SecurityDepositDividends_SecurityDepositInvestmentPools_InvestmentPoolId",
                    column: x => x.InvestmentPoolId,
                    principalTable: "SecurityDepositInvestmentPools",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Restrict);
                table.ForeignKey(
                    name: "FK_SecurityDepositDividends_SecurityDeposits_SecurityDepositId",
                    column: x => x.SecurityDepositId,
                    principalTable: "SecurityDeposits",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Restrict);
                table.ForeignKey(
                    name: "FK_SecurityDepositDividends_Tenants_TenantId",
                    column: x => x.TenantId,
                    principalTable: "Tenants",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Restrict);
            });

        migrationBuilder.CreateTable(
            name: "ChecklistItems",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "TEXT", nullable: false),
                ChecklistId = table.Column<Guid>(type: "TEXT", nullable: false),
                ArchivedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                ArchivedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                CategorySection = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                CreatedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                CreatedOn = table.Column<DateTime>(type: "TEXT", nullable: false),
                IsArchived = table.Column<bool>(type: "INTEGER", nullable: false),
                IsChecked = table.Column<bool>(type: "INTEGER", nullable: false),
                IsSampleData = table.Column<bool>(type: "INTEGER", nullable: false),
                ItemOrder = table.Column<int>(type: "INTEGER", nullable: false),
                ItemText = table.Column<string>(type: "TEXT", maxLength: 500, nullable: false),
                LastModifiedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                LastModifiedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                Notes = table.Column<string>(type: "TEXT", maxLength: 1000, nullable: true),
                OrganizationId = table.Column<Guid>(type: "TEXT", nullable: false),
                PhotoUrl = table.Column<string>(type: "TEXT", maxLength: 500, nullable: true),
                RequiresValue = table.Column<bool>(type: "INTEGER", nullable: false),
                SectionOrder = table.Column<int>(type: "INTEGER", nullable: false),
                Value = table.Column<string>(type: "TEXT", maxLength: 200, nullable: true)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_ChecklistItems", x => x.Id);
                table.ForeignKey(
                    name: "FK_ChecklistItems_Checklists_ChecklistId",
                    column: x => x.ChecklistId,
                    principalTable: "Checklists",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
            });

        migrationBuilder.CreateTable(
            name: "Tours",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "TEXT", nullable: false),
                ChecklistId = table.Column<Guid>(type: "TEXT", nullable: true),
                PropertyId = table.Column<Guid>(type: "TEXT", nullable: false),
                ProspectiveTenantId = table.Column<Guid>(type: "TEXT", nullable: false),
                ArchivedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                ArchivedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                CalendarEventId = table.Column<Guid>(type: "TEXT", nullable: true),
                ConductedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                CreatedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                CreatedOn = table.Column<DateTime>(type: "TEXT", nullable: false),
                DurationMinutes = table.Column<int>(type: "INTEGER", nullable: false),
                Feedback = table.Column<string>(type: "TEXT", maxLength: 2000, nullable: true),
                InterestLevel = table.Column<string>(type: "TEXT", maxLength: 50, nullable: true),
                IsArchived = table.Column<bool>(type: "INTEGER", nullable: false),
                IsSampleData = table.Column<bool>(type: "INTEGER", nullable: false),
                LastModifiedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                LastModifiedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                OrganizationId = table.Column<Guid>(type: "TEXT", nullable: false),
                ScheduledOn = table.Column<DateTime>(type: "TEXT", nullable: false),
                Status = table.Column<string>(type: "TEXT", maxLength: 50, nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_Tours", x => x.Id);
                table.ForeignKey(
                    name: "FK_Tours_Checklists_ChecklistId",
                    column: x => x.ChecklistId,
                    principalTable: "Checklists",
                    principalColumn: "Id");
                table.ForeignKey(
                    name: "FK_Tours_Properties_PropertyId",
                    column: x => x.PropertyId,
                    principalTable: "Properties",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Restrict);
                table.ForeignKey(
                    name: "FK_Tours_ProspectiveTenants_ProspectiveTenantId",
                    column: x => x.ProspectiveTenantId,
                    principalTable: "ProspectiveTenants",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Restrict);
            });

        migrationBuilder.CreateTable(
            name: "ApplicationScreenings",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "TEXT", nullable: false),
                RentalApplicationId = table.Column<Guid>(type: "TEXT", nullable: false),
                ArchivedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                ArchivedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                BackgroundCheckCompletedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                BackgroundCheckNotes = table.Column<string>(type: "TEXT", maxLength: 1000, nullable: true),
                BackgroundCheckPassed = table.Column<bool>(type: "INTEGER", nullable: true),
                BackgroundCheckRequested = table.Column<bool>(type: "INTEGER", nullable: false),
                BackgroundCheckRequestedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                CreatedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                CreatedOn = table.Column<DateTime>(type: "TEXT", nullable: false),
                CreditCheckCompletedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                CreditCheckNotes = table.Column<string>(type: "TEXT", maxLength: 1000, nullable: true),
                CreditCheckPassed = table.Column<bool>(type: "INTEGER", nullable: true),
                CreditCheckRequested = table.Column<bool>(type: "INTEGER", nullable: false),
                CreditCheckRequestedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                CreditScore = table.Column<int>(type: "INTEGER", nullable: true),
                IsArchived = table.Column<bool>(type: "INTEGER", nullable: false),
                IsSampleData = table.Column<bool>(type: "INTEGER", nullable: false),
                LastModifiedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                LastModifiedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                OrganizationId = table.Column<Guid>(type: "TEXT", nullable: false),
                OverallResult = table.Column<string>(type: "TEXT", maxLength: 50, nullable: false),
                ResultNotes = table.Column<string>(type: "TEXT", maxLength: 2000, nullable: true)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_ApplicationScreenings", x => x.Id);
                table.ForeignKey(
                    name: "FK_ApplicationScreenings_RentalApplications_RentalApplicationId",
                    column: x => x.RentalApplicationId,
                    principalTable: "RentalApplications",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
            });

        migrationBuilder.CreateTable(
            name: "LeaseOffers",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "TEXT", nullable: false),
                PropertyId = table.Column<Guid>(type: "TEXT", nullable: false),
                ProspectiveTenantId = table.Column<Guid>(type: "TEXT", nullable: false),
                RentalApplicationId = table.Column<Guid>(type: "TEXT", nullable: false),
                ArchivedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                ArchivedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                ConvertedLeaseId = table.Column<Guid>(type: "TEXT", nullable: true),
                CreatedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: false),
                CreatedOn = table.Column<DateTime>(type: "TEXT", nullable: false),
                EndDate = table.Column<DateTime>(type: "TEXT", nullable: false),
                ExpiresOn = table.Column<DateTime>(type: "TEXT", nullable: false),
                IsArchived = table.Column<bool>(type: "INTEGER", nullable: false),
                IsSampleData = table.Column<bool>(type: "INTEGER", nullable: false),
                LastModifiedBy = table.Column<string>(type: "TEXT", maxLength: 100, nullable: true),
                LastModifiedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                MonthlyRent = table.Column<decimal>(type: "decimal(18,2)", nullable: false),
                Notes = table.Column<string>(type: "TEXT", maxLength: 1000, nullable: false),
                OfferedOn = table.Column<DateTime>(type: "TEXT", nullable: false),
                OrganizationId = table.Column<Guid>(type: "TEXT", nullable: false),
                RespondedOn = table.Column<DateTime>(type: "TEXT", nullable: true),
                ResponseNotes = table.Column<string>(type: "TEXT", maxLength: 500, nullable: true),
                SecurityDeposit = table.Column<decimal>(type: "decimal(18,2)", nullable: false),
                StartDate = table.Column<DateTime>(type: "TEXT", nullable: false),
                Status = table.Column<string>(type: "TEXT", maxLength: 50, nullable: false),
                Terms = table.Column<string>(type: "TEXT", maxLength: 2000, nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_LeaseOffers", x => x.Id);
                table.ForeignKey(
                    name: "FK_LeaseOffers_Properties_PropertyId",
                    column: x => x.PropertyId,
                    principalTable: "Properties",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
                table.ForeignKey(
                    name: "FK_LeaseOffers_ProspectiveTenants_ProspectiveTenantId",
                    column: x => x.ProspectiveTenantId,
                    principalTable: "ProspectiveTenants",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
                table.ForeignKey(
                    name: "FK_LeaseOffers_RentalApplications_RentalApplicationId",
                    column: x => x.RentalApplicationId,
                    principalTable: "RentalApplications",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
            });

        migrationBuilder.InsertData(
            table: "ChecklistTemplates",
            columns: new[] { "Id", "ArchivedBy", "ArchivedOn", "Category", "CreatedBy", "CreatedOn", "Description", "IsArchived", "IsSampleData", "IsSystemTemplate", "LastModifiedBy", "LastModifiedOn", "Name", "OrganizationId" },
            values: new object[,]
            {
                { new Guid("00000000-0000-0000-0001-000000000001"), null, null, "Tour", "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), "Standard property showing checklist", false, false, true, null, null, "Property Tour", new Guid("00000000-0000-0000-0000-000000000000") },
                { new Guid("00000000-0000-0000-0001-000000000002"), null, null, "MoveIn", "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), "Move-in inspection checklist", false, false, true, null, null, "Move-In", new Guid("00000000-0000-0000-0000-000000000000") },
                { new Guid("00000000-0000-0000-0001-000000000003"), null, null, "MoveOut", "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), "Move-out inspection checklist", false, false, true, null, null, "Move-Out", new Guid("00000000-0000-0000-0000-000000000000") },
                { new Guid("00000000-0000-0000-0001-000000000004"), null, null, "Tour", "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), "Open house event checklist", false, false, true, null, null, "Open House", new Guid("00000000-0000-0000-0000-000000000000") }
            });

        migrationBuilder.InsertData(
            table: "ChecklistTemplateItems",
            columns: new[] { "Id", "AllowsNotes", "ArchivedBy", "ArchivedOn", "CategorySection", "ChecklistTemplateId", "CreatedBy", "CreatedOn", "IsArchived", "IsRequired", "IsSampleData", "ItemOrder", "ItemText", "LastModifiedBy", "LastModifiedOn", "OrganizationId", "RequiresValue", "SectionOrder" },
            values: new object[,]
            {
                { new Guid("00000000-0000-0000-0002-000000000001"), true, null, null, "Arrival & Introduction", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 1, "Greeted prospect and verified appointment", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 1 },
                { new Guid("00000000-0000-0000-0002-000000000002"), true, null, null, "Arrival & Introduction", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 2, "Reviewed property exterior and curb appeal", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 1 },
                { new Guid("00000000-0000-0000-0002-000000000003"), true, null, null, "Arrival & Introduction", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 3, "Showed parking area/garage", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 1 },
                { new Guid("00000000-0000-0000-0002-000000000004"), true, null, null, "Interior Tour", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 4, "Toured living room/common areas", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 2 },
                { new Guid("00000000-0000-0000-0002-000000000005"), true, null, null, "Interior Tour", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 5, "Showed all bedrooms", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 2 },
                { new Guid("00000000-0000-0000-0002-000000000006"), true, null, null, "Interior Tour", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 6, "Showed all bathrooms", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 2 },
                { new Guid("00000000-0000-0000-0002-000000000007"), true, null, null, "Kitchen & Appliances", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 7, "Toured kitchen and demonstrated appliances", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 3 },
                { new Guid("00000000-0000-0000-0002-000000000008"), true, null, null, "Kitchen & Appliances", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 8, "Explained which appliances are included", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 3 },
                { new Guid("00000000-0000-0000-0002-000000000009"), true, null, null, "Utilities & Systems", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 9, "Explained HVAC system and thermostat controls", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 4 },
                { new Guid("00000000-0000-0000-0002-000000000010"), true, null, null, "Utilities & Systems", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 10, "Reviewed utility responsibilities (tenant vs landlord)", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 4 },
                { new Guid("00000000-0000-0000-0002-000000000011"), true, null, null, "Utilities & Systems", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 11, "Showed water heater location", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 4 },
                { new Guid("00000000-0000-0000-0002-000000000012"), true, null, null, "Storage & Amenities", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 12, "Showed storage areas (closets, attic, basement)", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 5 },
                { new Guid("00000000-0000-0000-0002-000000000013"), true, null, null, "Storage & Amenities", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 13, "Showed laundry facilities", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 5 },
                { new Guid("00000000-0000-0000-0002-000000000014"), true, null, null, "Storage & Amenities", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 14, "Showed outdoor space (yard, patio, balcony)", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 5 },
                { new Guid("00000000-0000-0000-0002-000000000015"), true, null, null, "Lease Terms", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 15, "Discussed monthly rent amount", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 6 },
                { new Guid("00000000-0000-0000-0002-000000000016"), true, null, null, "Lease Terms", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 16, "Explained security deposit and move-in costs", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 6 },
                { new Guid("00000000-0000-0000-0002-000000000017"), true, null, null, "Lease Terms", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 17, "Reviewed lease term length and start date", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 6 },
                { new Guid("00000000-0000-0000-0002-000000000018"), true, null, null, "Lease Terms", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 18, "Explained pet policy", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 6 },
                { new Guid("00000000-0000-0000-0002-000000000019"), true, null, null, "Next Steps", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 19, "Explained application process and requirements", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 7 },
                { new Guid("00000000-0000-0000-0002-000000000020"), true, null, null, "Next Steps", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 20, "Reviewed screening process (background, credit check)", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 7 },
                { new Guid("00000000-0000-0000-0002-000000000021"), true, null, null, "Next Steps", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 21, "Answered all prospect questions", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 7 },
                { new Guid("00000000-0000-0000-0002-000000000022"), true, null, null, "Assessment", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 22, "Prospect Interest Level", null, null, new Guid("00000000-0000-0000-0000-000000000000"), true, 8 },
                { new Guid("00000000-0000-0000-0002-000000000023"), true, null, null, "Assessment", new Guid("00000000-0000-0000-0001-000000000001"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 23, "Overall showing feedback and notes", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 8 },
                { new Guid("00000000-0000-0000-0002-000000000024"), true, null, null, "General", new Guid("00000000-0000-0000-0001-000000000002"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 1, "Document property condition", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 1 },
                { new Guid("00000000-0000-0000-0002-000000000025"), true, null, null, "General", new Guid("00000000-0000-0000-0001-000000000002"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 2, "Collect keys and access codes", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 1 },
                { new Guid("00000000-0000-0000-0002-000000000026"), true, null, null, "General", new Guid("00000000-0000-0000-0001-000000000002"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 3, "Review lease terms with tenant", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 1 },
                { new Guid("00000000-0000-0000-0002-000000000027"), true, null, null, "General", new Guid("00000000-0000-0000-0001-000000000003"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 1, "Inspect property condition", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 1 },
                { new Guid("00000000-0000-0000-0002-000000000028"), true, null, null, "General", new Guid("00000000-0000-0000-0001-000000000003"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 2, "Collect all keys and access devices", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 1 },
                { new Guid("00000000-0000-0000-0002-000000000029"), true, null, null, "General", new Guid("00000000-0000-0000-0001-000000000003"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 3, "Document damages and needed repairs", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 1 },
                { new Guid("00000000-0000-0000-0002-000000000030"), true, null, null, "Preparation", new Guid("00000000-0000-0000-0001-000000000004"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 1, "Set up signage and directional markers", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 1 },
                { new Guid("00000000-0000-0000-0002-000000000031"), true, null, null, "Preparation", new Guid("00000000-0000-0000-0001-000000000004"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 2, "Prepare information packets", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 1 },
                { new Guid("00000000-0000-0000-0002-000000000032"), true, null, null, "Preparation", new Guid("00000000-0000-0000-0001-000000000004"), "", new DateTime(2025, 11, 30, 0, 0, 0, 0, DateTimeKind.Utc), false, true, false, 3, "Set up visitor sign-in sheet", null, null, new Guid("00000000-0000-0000-0000-000000000000"), false, 1 }
            });

        migrationBuilder.CreateIndex(
            name: "IX_SecurityDeposits_InInvestmentPool",
            table: "SecurityDeposits",
            column: "InInvestmentPool");

        migrationBuilder.CreateIndex(
            name: "IX_ApplicationScreenings_OrganizationId",
            table: "ApplicationScreenings",
            column: "OrganizationId");

        migrationBuilder.CreateIndex(
            name: "IX_ApplicationScreenings_OverallResult",
            table: "ApplicationScreenings",
            column: "OverallResult");

        migrationBuilder.CreateIndex(
            name: "IX_ApplicationScreenings_RentalApplicationId",
            table: "ApplicationScreenings",
            column: "RentalApplicationId",
            unique: true);

        migrationBuilder.CreateIndex(
            name: "IX_ChecklistItems_ChecklistId",
            table: "ChecklistItems",
            column: "ChecklistId");

        migrationBuilder.CreateIndex(
            name: "IX_Checklists_ChecklistTemplateId",
            table: "Checklists",
            column: "ChecklistTemplateId");

        migrationBuilder.CreateIndex(
            name: "IX_Checklists_ChecklistType",
            table: "Checklists",
            column: "ChecklistType");

        migrationBuilder.CreateIndex(
            name: "IX_Checklists_CompletedOn",
            table: "Checklists",
            column: "CompletedOn");

        migrationBuilder.CreateIndex(
            name: "IX_Checklists_DocumentId",
            table: "Checklists",
            column: "DocumentId");

        migrationBuilder.CreateIndex(
            name: "IX_Checklists_LeaseId",
            table: "Checklists",
            column: "LeaseId");

        migrationBuilder.CreateIndex(
            name: "IX_Checklists_PropertyId",
            table: "Checklists",
            column: "PropertyId");

        migrationBuilder.CreateIndex(
            name: "IX_Checklists_Status",
            table: "Checklists",
            column: "Status");

        migrationBuilder.CreateIndex(
            name: "IX_ChecklistTemplateItems_ChecklistTemplateId",
            table: "ChecklistTemplateItems",
            column: "ChecklistTemplateId");

        migrationBuilder.CreateIndex(
            name: "IX_ChecklistTemplates_Category",
            table: "ChecklistTemplates",
            column: "Category");

        migrationBuilder.CreateIndex(
            name: "IX_ChecklistTemplates_OrganizationId",
            table: "ChecklistTemplates",
            column: "OrganizationId");

        migrationBuilder.CreateIndex(
            name: "IX_LeaseOffers_PropertyId",
            table: "LeaseOffers",
            column: "PropertyId");

        migrationBuilder.CreateIndex(
            name: "IX_LeaseOffers_ProspectiveTenantId",
            table: "LeaseOffers",
            column: "ProspectiveTenantId");

        migrationBuilder.CreateIndex(
            name: "IX_LeaseOffers_RentalApplicationId",
            table: "LeaseOffers",
            column: "RentalApplicationId");

        migrationBuilder.CreateIndex(
            name: "IX_OrganizationEmailSettings_OrganizationId",
            table: "OrganizationEmailSettings",
            column: "OrganizationId",
            unique: true);

        migrationBuilder.CreateIndex(
            name: "IX_OrganizationSMSSettings_OrganizationId",
            table: "OrganizationSMSSettings",
            column: "OrganizationId",
            unique: true);

        migrationBuilder.CreateIndex(
            name: "IX_ProspectiveTenants_Email",
            table: "ProspectiveTenants",
            column: "Email");

        migrationBuilder.CreateIndex(
            name: "IX_ProspectiveTenants_InterestedPropertyId",
            table: "ProspectiveTenants",
            column: "InterestedPropertyId");

        migrationBuilder.CreateIndex(
            name: "IX_ProspectiveTenants_OrganizationId",
            table: "ProspectiveTenants",
            column: "OrganizationId");

        migrationBuilder.CreateIndex(
            name: "IX_ProspectiveTenants_Status",
            table: "ProspectiveTenants",
            column: "Status");

        migrationBuilder.CreateIndex(
            name: "IX_RentalApplications_AppliedOn",
            table: "RentalApplications",
            column: "AppliedOn");

        migrationBuilder.CreateIndex(
            name: "IX_RentalApplications_OrganizationId",
            table: "RentalApplications",
            column: "OrganizationId");

        migrationBuilder.CreateIndex(
            name: "IX_RentalApplications_PropertyId",
            table: "RentalApplications",
            column: "PropertyId");

        migrationBuilder.CreateIndex(
            name: "IX_RentalApplications_ProspectiveTenantId",
            table: "RentalApplications",
            column: "ProspectiveTenantId");

        migrationBuilder.CreateIndex(
            name: "IX_RentalApplications_Status",
            table: "RentalApplications",
            column: "Status");

        migrationBuilder.CreateIndex(
            name: "IX_SecurityDepositDividends_InvestmentPoolId",
            table: "SecurityDepositDividends",
            column: "InvestmentPoolId");

        migrationBuilder.CreateIndex(
            name: "IX_SecurityDepositDividends_LeaseId",
            table: "SecurityDepositDividends",
            column: "LeaseId");

        migrationBuilder.CreateIndex(
            name: "IX_SecurityDepositDividends_SecurityDepositId",
            table: "SecurityDepositDividends",
            column: "SecurityDepositId");

        migrationBuilder.CreateIndex(
            name: "IX_SecurityDepositDividends_Status",
            table: "SecurityDepositDividends",
            column: "Status");

        migrationBuilder.CreateIndex(
            name: "IX_SecurityDepositDividends_TenantId",
            table: "SecurityDepositDividends",
            column: "TenantId");

        migrationBuilder.CreateIndex(
            name: "IX_SecurityDepositDividends_Year",
            table: "SecurityDepositDividends",
            column: "Year");

        migrationBuilder.CreateIndex(
            name: "IX_SecurityDepositInvestmentPools_OrganizationId",
            table: "SecurityDepositInvestmentPools",
            column: "OrganizationId");

        migrationBuilder.CreateIndex(
            name: "IX_SecurityDepositInvestmentPools_Status",
            table: "SecurityDepositInvestmentPools",
            column: "Status");

        migrationBuilder.CreateIndex(
            name: "IX_SecurityDepositInvestmentPools_Year",
            table: "SecurityDepositInvestmentPools",
            column: "Year",
            unique: true);

        migrationBuilder.CreateIndex(
            name: "IX_Tours_ChecklistId",
            table: "Tours",
            column: "ChecklistId");

        migrationBuilder.CreateIndex(
            name: "IX_Tours_OrganizationId",
            table: "Tours",
            column: "OrganizationId");

        migrationBuilder.CreateIndex(
            name: "IX_Tours_PropertyId",
            table: "Tours",
            column: "PropertyId");

        migrationBuilder.CreateIndex(
            name: "IX_Tours_ProspectiveTenantId",
            table: "Tours",
            column: "ProspectiveTenantId");

        migrationBuilder.CreateIndex(
            name: "IX_Tours_ScheduledOn",
            table: "Tours",
            column: "ScheduledOn");

        migrationBuilder.CreateIndex(
            name: "IX_Tours_Status",
            table: "Tours",
            column: "Status");
    }
}
